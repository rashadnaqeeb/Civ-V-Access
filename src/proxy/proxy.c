/*
 * Lua 5.1 Proxy DLL for Civilization V Accessibility
 *
 * Replaces lua51_Win32.dll. Forwards all calls to lua51_original.dll,
 * hooks luaL_openlibs to inject Tolk screen reader bindings into every Lua
 * state, hooks lua_setfenv to propagate the tolk, civvaccess_shared,
 * civvaccess_keys, audio, browser, and rpc tables into every sandboxed
 * environment, and hooks luaL_loadbuffer to append the accessibility
 * bootstrap to known scenario copies of wrapped screens. The
 * accessibility payload itself ships as a DLC at Assets/DLC/DLC_CivVAccess/
 * and is ingested natively by the engine at boot; the proxy does not
 * activate any mod.
 */
#pragma comment(lib, "User32.lib")
#pragma comment(lib, "Ole32.lib")
#pragma comment(lib, "Winhttp.lib")
#pragma comment(lib, "Shell32.lib")
#pragma comment(lib, "Ws2_32.lib")

/* winsock2.h must precede windows.h, which otherwise drags in the
   incompatible winsock 1 header. */
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <winhttp.h>
#include <shellapi.h>
#include <shlobj.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <stdarg.h>

/* === miniaudio single-header library ===
   Only WAV decoding is enabled; we disable encoding / generation / null backend
   and the non-WAV decoders to keep the DLL size down. Implementation macro
   lives here (proxy.c is the only TU in this DLL). */
#define MA_NO_ENCODING
#define MA_NO_GENERATION
#define MA_NO_NULL
#define MA_NO_MP3
#define MA_NO_FLAC
#define MA_NO_VORBIS
#define MINIAUDIO_IMPLEMENTATION
#include "../../third_party/miniaudio/miniaudio.h"

/* === Lua constants === */
#define LUA_GLOBALSINDEX (-10002)
#define LUA_TNIL 0

/* === Minimal Lua types === */
typedef struct lua_State lua_State;
typedef int (*lua_CFunction)(lua_State *L);
typedef void * (*lua_Alloc)(void *ud, void *ptr, size_t osize, size_t nsize);
typedef struct luaL_Reg { const char *name; lua_CFunction func; } luaL_Reg;

/* Accessibility DLC GUID (Assets/DLC/DLC_CivVAccess/CivVAccess_2.Civ5Pkg).
   Retained here only as a comment anchor; the proxy no longer activates
   the DLC -- it is ingested natively by the engine at boot. */
/* {40A9DF7B-AE9F-48DB-ABB5-44AFE0420524} */

/* === Debug log === */
static FILE *g_logfile = NULL;

static void proxy_log(const char *fmt, ...) {
    if (!g_logfile) return;
    va_list ap;
    va_start(ap, fmt);
    vfprintf(g_logfile, fmt, ap);
    va_end(ap);
    fflush(g_logfile);
}

/* === Dev server: state shared with the Tolk, key and window hooks ===
   The server itself lives in its own section further down. These globals
   sit up here because the Tolk wrappers, the modifier probes, the audio
   focus gate and the window subclass all read them. Every one of them is
   inert unless g_devEnabled, which only an explicit marker file or env var
   sets (dev_init_config, called from DllMain). */
static int g_devEnabled = 0;
/* 1 = mod speech and mod audio cues are silenced while an agent drives.
   Set by any driving request, cleared by /mute or the player's next
   physical key press or click (keepfocus_wndproc). */
static volatile LONG g_devMuted = 0;
/* The audio gate is applied on the game thread (devserver.poll), never
   from the HTTP thread, so a mute flip only marks it dirty there. */
static volatile LONG g_devMuteDirty = 0;
/* Modifier bits (1 Shift, 2 Ctrl, 4 Alt) the dev server is holding down
   for an injected chord. civvaccess_keys ORs them into the hardware state,
   because GetAsyncKeyState never sees a posted WM_KEYDOWN. */
static volatile LONG g_devInjectedMods = 0;
/* Injected key-downs the game window's procedure has received. /input
   compares it before and after a chord to report whether the game's message
   loop delivered the key to the window at all. */
static volatile LONG g_devInjectSeen = 0;
/* lParam bit 28 (reserved by Win32 for keyboard messages) marks a key the
   dev server posted, so the window subclass can tell it from a physical
   press. */
#define DEV_INJECT_MARK 0x10000000

/* Ring of numbered lines (speech, mod log). Indices are global and
   monotonic; slot = index % DEV_RING_SIZE. */
#define DEV_RING_SIZE 2000
#define DEV_LINE_INTERRUPT 1
typedef struct {
    char *text;
    unsigned flags;
    DWORD ms;
} dev_line_t;
typedef struct {
    CRITICAL_SECTION lock;
    dev_line_t lines[DEV_RING_SIZE];
    unsigned next;
    DWORD lastMs;
} dev_ring_t;
static dev_ring_t g_devSpeech;
static dev_ring_t g_devLog;
static DWORD g_devStartMs = 0;

static void dev_ring_push(dev_ring_t *r, const char *text, size_t len, unsigned flags) {
    char *copy;
    dev_line_t *slot;
    if (!g_devEnabled || text == NULL) return;
    copy = (char *)malloc(len + 1);
    if (!copy) return;
    memcpy(copy, text, len);
    copy[len] = 0;
    EnterCriticalSection(&r->lock);
    slot = &r->lines[r->next % DEV_RING_SIZE];
    free(slot->text);
    slot->text = copy;
    slot->flags = flags;
    slot->ms = GetTickCount() - g_devStartMs;
    r->lastMs = GetTickCount();
    r->next++;
    LeaveCriticalSection(&r->lock);
}

/* === Original DLL === */
static HMODULE hOriginal = NULL;
static HINSTANCE g_hProxyDll = NULL;
static int g_stateCounter = 0;

/* === Function pointer table for ALL exports === */
static FARPROC orig[128] = {0};

/* Index enum - order must match export_names[] exactly */
enum {
    I_luaL_addlstring, I_luaL_addstring, I_luaL_addvalue, I_luaL_argerror,
    I_luaL_buffinit, I_luaL_callmeta, I_luaL_checkany, I_luaL_checkinteger,
    I_luaL_checklstring, I_luaL_checknumber, I_luaL_checkoption, I_luaL_checkstack,
    I_luaL_checktype, I_luaL_checkudata, I_luaL_error, I_luaL_findtable,
    I_luaL_getmetafield, I_luaL_gsub, I_luaL_loadbuffer, I_luaL_loadfile,
    I_luaL_loadstring, I_luaL_newmetatable, I_luaL_newstate, I_luaL_openlib,
    I_luaL_openlibs, I_luaL_optinteger, I_luaL_optlstring, I_luaL_optnumber,
    I_luaL_prepbuffer, I_luaL_pushresult, I_luaL_ref, I_luaL_register,
    I_luaL_typerror, I_luaL_unref, I_luaL_where,
    I_lua_atpanic, I_lua_call, I_lua_checkstack, I_lua_close, I_lua_concat,
    I_lua_cpcall, I_lua_createtable, I_lua_dump, I_lua_equal, I_lua_error,
    I_lua_gc, I_lua_getallocf, I_lua_getfenv, I_lua_getfield, I_lua_gethook,
    I_lua_gethookcount, I_lua_gethookmask, I_lua_getinfo, I_lua_getlocal,
    I_lua_getmetatable, I_lua_getstack, I_lua_gettable, I_lua_gettop,
    I_lua_getupvalue, I_lua_insert, I_lua_iscfunction, I_lua_isnumber,
    I_lua_isstring, I_lua_isuserdata, I_lua_lessthan, I_lua_load,
    I_lua_newstate, I_lua_newthread, I_lua_newuserdata, I_lua_next,
    I_lua_objlen, I_lua_pcall, I_lua_pushboolean, I_lua_pushcclosure,
    I_lua_pushfstring, I_lua_pushinteger, I_lua_pushlightuserdata, I_lua_pushlstring,
    I_lua_pushnil, I_lua_pushnumber, I_lua_pushstring, I_lua_pushthread,
    I_lua_pushvalue, I_lua_pushvfstring, I_lua_rawequal, I_lua_rawget,
    I_lua_rawgeti, I_lua_rawset, I_lua_rawseti, I_lua_remove, I_lua_replace,
    I_lua_resume, I_lua_setallocf, I_lua_setfenv, I_lua_setfield, I_lua_sethook,
    I_lua_setlevel, I_lua_setlocal, I_lua_setmetatable, I_lua_settable,
    I_lua_settop, I_lua_setupvalue, I_lua_status, I_lua_toboolean,
    I_lua_tocfunction, I_lua_tointeger, I_lua_tolstring, I_lua_tonumber,
    I_lua_topointer, I_lua_tothread, I_lua_touserdata, I_lua_type,
    I_lua_typename, I_lua_xmove, I_lua_yield,
    I_COUNT
};

static const char *export_names[] = {
    "luaL_addlstring", "luaL_addstring", "luaL_addvalue", "luaL_argerror",
    "luaL_buffinit", "luaL_callmeta", "luaL_checkany", "luaL_checkinteger",
    "luaL_checklstring", "luaL_checknumber", "luaL_checkoption", "luaL_checkstack",
    "luaL_checktype", "luaL_checkudata", "luaL_error", "luaL_findtable",
    "luaL_getmetafield", "luaL_gsub", "luaL_loadbuffer", "luaL_loadfile",
    "luaL_loadstring", "luaL_newmetatable", "luaL_newstate", "luaL_openlib",
    "luaL_openlibs", "luaL_optinteger", "luaL_optlstring", "luaL_optnumber",
    "luaL_prepbuffer", "luaL_pushresult", "luaL_ref", "luaL_register",
    "luaL_typerror", "luaL_unref", "luaL_where",
    "lua_atpanic", "lua_call", "lua_checkstack", "lua_close", "lua_concat",
    "lua_cpcall", "lua_createtable", "lua_dump", "lua_equal", "lua_error",
    "lua_gc", "lua_getallocf", "lua_getfenv", "lua_getfield", "lua_gethook",
    "lua_gethookcount", "lua_gethookmask", "lua_getinfo", "lua_getlocal",
    "lua_getmetatable", "lua_getstack", "lua_gettable", "lua_gettop",
    "lua_getupvalue", "lua_insert", "lua_iscfunction", "lua_isnumber",
    "lua_isstring", "lua_isuserdata", "lua_lessthan", "lua_load",
    "lua_newstate", "lua_newthread", "lua_newuserdata", "lua_next",
    "lua_objlen", "lua_pcall", "lua_pushboolean", "lua_pushcclosure",
    "lua_pushfstring", "lua_pushinteger", "lua_pushlightuserdata", "lua_pushlstring",
    "lua_pushnil", "lua_pushnumber", "lua_pushstring", "lua_pushthread",
    "lua_pushvalue", "lua_pushvfstring", "lua_rawequal", "lua_rawget",
    "lua_rawgeti", "lua_rawset", "lua_rawseti", "lua_remove", "lua_replace",
    "lua_resume", "lua_setallocf", "lua_setfenv", "lua_setfield", "lua_sethook",
    "lua_setlevel", "lua_setlocal", "lua_setmetatable", "lua_settable",
    "lua_settop", "lua_setupvalue", "lua_status", "lua_toboolean",
    "lua_tocfunction", "lua_tointeger", "lua_tolstring", "lua_tonumber",
    "lua_topointer", "lua_tothread", "lua_touserdata", "lua_type",
    "lua_typename", "lua_xmove", "lua_yield"
};

/* === Naked jump trampolines for forwarded functions === */
#define TRAMPOLINE(name, idx) \
    __declspec(naked) void __cdecl _fwd_##name(void) { \
        __asm { jmp dword ptr [orig + idx * 4] } \
    }

TRAMPOLINE(luaL_addlstring, 0)   TRAMPOLINE(luaL_addstring, 1)
TRAMPOLINE(luaL_addvalue, 2)     TRAMPOLINE(luaL_argerror, 3)
TRAMPOLINE(luaL_buffinit, 4)     TRAMPOLINE(luaL_callmeta, 5)
TRAMPOLINE(luaL_checkany, 6)     TRAMPOLINE(luaL_checkinteger, 7)
TRAMPOLINE(luaL_checklstring, 8) TRAMPOLINE(luaL_checknumber, 9)
TRAMPOLINE(luaL_checkoption, 10) TRAMPOLINE(luaL_checkstack, 11)
TRAMPOLINE(luaL_checktype, 12)   TRAMPOLINE(luaL_checkudata, 13)
TRAMPOLINE(luaL_error, 14)       TRAMPOLINE(luaL_findtable, 15)
TRAMPOLINE(luaL_getmetafield, 16) TRAMPOLINE(luaL_gsub, 17)
/* 18 = luaL_loadbuffer - hooked */
TRAMPOLINE(luaL_loadfile, 19)
TRAMPOLINE(luaL_loadstring, 20)  TRAMPOLINE(luaL_newmetatable, 21)
/* 22 = luaL_newstate - hooked */
TRAMPOLINE(luaL_openlib, 23)
/* 24 = luaL_openlibs - hooked */
TRAMPOLINE(luaL_optinteger, 25)  TRAMPOLINE(luaL_optlstring, 26)
TRAMPOLINE(luaL_optnumber, 27)   TRAMPOLINE(luaL_prepbuffer, 28)
TRAMPOLINE(luaL_pushresult, 29)  TRAMPOLINE(luaL_ref, 30)
TRAMPOLINE(luaL_register, 31)    TRAMPOLINE(luaL_typerror, 32)
TRAMPOLINE(luaL_unref, 33)       TRAMPOLINE(luaL_where, 34)
TRAMPOLINE(lua_atpanic, 35)      TRAMPOLINE(lua_call, 36)
TRAMPOLINE(lua_checkstack, 37)   TRAMPOLINE(lua_close, 38)
TRAMPOLINE(lua_concat, 39)       TRAMPOLINE(lua_cpcall, 40)
TRAMPOLINE(lua_createtable, 41)  TRAMPOLINE(lua_dump, 42)
TRAMPOLINE(lua_equal, 43)        TRAMPOLINE(lua_error, 44)
TRAMPOLINE(lua_gc, 45)           TRAMPOLINE(lua_getallocf, 46)
TRAMPOLINE(lua_getfenv, 47)      TRAMPOLINE(lua_getfield, 48)
TRAMPOLINE(lua_gethook, 49)      TRAMPOLINE(lua_gethookcount, 50)
TRAMPOLINE(lua_gethookmask, 51)  TRAMPOLINE(lua_getinfo, 52)
TRAMPOLINE(lua_getlocal, 53)     TRAMPOLINE(lua_getmetatable, 54)
TRAMPOLINE(lua_getstack, 55)     TRAMPOLINE(lua_gettable, 56)
TRAMPOLINE(lua_gettop, 57)       TRAMPOLINE(lua_getupvalue, 58)
TRAMPOLINE(lua_insert, 59)       TRAMPOLINE(lua_iscfunction, 60)
TRAMPOLINE(lua_isnumber, 61)     TRAMPOLINE(lua_isstring, 62)
TRAMPOLINE(lua_isuserdata, 63)   TRAMPOLINE(lua_lessthan, 64)
TRAMPOLINE(lua_load, 65)
/* 66 = lua_newstate - hooked */
TRAMPOLINE(lua_newthread, 67)    TRAMPOLINE(lua_newuserdata, 68)
TRAMPOLINE(lua_next, 69)         TRAMPOLINE(lua_objlen, 70)
TRAMPOLINE(lua_pcall, 71)        TRAMPOLINE(lua_pushboolean, 72)
TRAMPOLINE(lua_pushcclosure, 73) TRAMPOLINE(lua_pushfstring, 74)
TRAMPOLINE(lua_pushinteger, 75)  TRAMPOLINE(lua_pushlightuserdata, 76)
TRAMPOLINE(lua_pushlstring, 77)  TRAMPOLINE(lua_pushnil, 78)
TRAMPOLINE(lua_pushnumber, 79)   TRAMPOLINE(lua_pushstring, 80)
TRAMPOLINE(lua_pushthread, 81)   TRAMPOLINE(lua_pushvalue, 82)
TRAMPOLINE(lua_pushvfstring, 83) TRAMPOLINE(lua_rawequal, 84)
TRAMPOLINE(lua_rawget, 85)       TRAMPOLINE(lua_rawgeti, 86)
TRAMPOLINE(lua_rawset, 87)       TRAMPOLINE(lua_rawseti, 88)
TRAMPOLINE(lua_remove, 89)       TRAMPOLINE(lua_replace, 90)
TRAMPOLINE(lua_resume, 91)       TRAMPOLINE(lua_setallocf, 92)
/* 93 = lua_setfenv - hooked */
TRAMPOLINE(lua_setfield, 94)
TRAMPOLINE(lua_sethook, 95)      TRAMPOLINE(lua_setlevel, 96)
TRAMPOLINE(lua_setlocal, 97)     TRAMPOLINE(lua_setmetatable, 98)
TRAMPOLINE(lua_settable, 99)     TRAMPOLINE(lua_settop, 100)
TRAMPOLINE(lua_setupvalue, 101)  TRAMPOLINE(lua_status, 102)
TRAMPOLINE(lua_toboolean, 103)   TRAMPOLINE(lua_tocfunction, 104)
TRAMPOLINE(lua_tointeger, 105)   TRAMPOLINE(lua_tolstring, 106)
TRAMPOLINE(lua_tonumber, 107)    TRAMPOLINE(lua_topointer, 108)
TRAMPOLINE(lua_tothread, 109)    TRAMPOLINE(lua_touserdata, 110)
TRAMPOLINE(lua_type, 111)        TRAMPOLINE(lua_typename, 112)
TRAMPOLINE(lua_xmove, 113)       TRAMPOLINE(lua_yield, 114)

/* === Typed pointers for functions we call directly === */
typedef void (__cdecl *pfn_luaL_register)(lua_State *, const char *, const luaL_Reg *);
typedef const char * (__cdecl *pfn_luaL_checklstring)(lua_State *, int, size_t *);
typedef int (__cdecl *pfn_lua_toboolean)(lua_State *, int);
typedef void (__cdecl *pfn_lua_pushboolean)(lua_State *, int);
typedef void (__cdecl *pfn_lua_pushnil)(lua_State *);
typedef void (__cdecl *pfn_lua_pushstring)(lua_State *, const char *);
typedef int (__cdecl *pfn_lua_gettop)(lua_State *);
typedef void (__cdecl *pfn_lua_settop)(lua_State *, int);
typedef void (__cdecl *pfn_lua_getfield)(lua_State *, int, const char *);
typedef void (__cdecl *pfn_lua_setfield)(lua_State *, int, const char *);
typedef int (__cdecl *pfn_lua_type)(lua_State *, int);
typedef void (__cdecl *pfn_lua_createtable)(lua_State *, int, int);
typedef ptrdiff_t lua_Integer;
typedef void (__cdecl *pfn_lua_pushinteger)(lua_State *, lua_Integer);
typedef lua_Integer (__cdecl *pfn_lua_tointeger)(lua_State *, int);
typedef double (__cdecl *pfn_lua_tonumber)(lua_State *, int);
typedef void (__cdecl *pfn_lua_pushcclosure)(lua_State *, lua_CFunction, int);
typedef void (__cdecl *pfn_lua_pushlstring)(lua_State *, const char *, size_t);

#define ORIG_luaL_register  ((pfn_luaL_register)orig[I_luaL_register])
#define ORIG_luaL_checklstring ((pfn_luaL_checklstring)orig[I_luaL_checklstring])
#define ORIG_lua_toboolean  ((pfn_lua_toboolean)orig[I_lua_toboolean])
#define ORIG_lua_pushboolean ((pfn_lua_pushboolean)orig[I_lua_pushboolean])
#define ORIG_lua_pushnil    ((pfn_lua_pushnil)orig[I_lua_pushnil])
#define ORIG_lua_pushstring ((pfn_lua_pushstring)orig[I_lua_pushstring])
#define ORIG_lua_gettop     ((pfn_lua_gettop)orig[I_lua_gettop])
#define ORIG_lua_settop     ((pfn_lua_settop)orig[I_lua_settop])
#define ORIG_lua_getfield   ((pfn_lua_getfield)orig[I_lua_getfield])
#define ORIG_lua_setfield   ((pfn_lua_setfield)orig[I_lua_setfield])
#define ORIG_lua_type       ((pfn_lua_type)orig[I_lua_type])
#define ORIG_lua_createtable ((pfn_lua_createtable)orig[I_lua_createtable])
#define ORIG_lua_pushinteger ((pfn_lua_pushinteger)orig[I_lua_pushinteger])
#define ORIG_lua_tointeger   ((pfn_lua_tointeger)orig[I_lua_tointeger])
#define ORIG_lua_tonumber    ((pfn_lua_tonumber)orig[I_lua_tonumber])
#define ORIG_lua_pushcclosure ((pfn_lua_pushcclosure)orig[I_lua_pushcclosure])
#define ORIG_lua_pushlstring ((pfn_lua_pushlstring)orig[I_lua_pushlstring])

/* === Tolk === */
static HMODULE hTolk = NULL;
static int g_tolkInit = 0;

typedef void (__cdecl *pfnTolk_Load)(void);
typedef void (__cdecl *pfnTolk_Unload)(void);
typedef void (__cdecl *pfnTolk_TrySAPI)(int);
typedef void (__cdecl *pfnTolk_PreferSAPI)(int);
typedef const wchar_t * (__cdecl *pfnTolk_DetectScreenReader)(void);
typedef int (__cdecl *pfnTolk_HasSpeech)(void);
typedef int (__cdecl *pfnTolk_HasBraille)(void);
typedef int (__cdecl *pfnTolk_Output)(const wchar_t *, int);
typedef int (__cdecl *pfnTolk_Speak)(const wchar_t *, int);
typedef int (__cdecl *pfnTolk_Braille)(const wchar_t *);
typedef int (__cdecl *pfnTolk_Silence)(void);
typedef int (__cdecl *pfnTolk_IsLoaded)(void);
typedef int (__cdecl *pfnTolk_IsSpeaking)(void);

static pfnTolk_Load pTolk_Load;
static pfnTolk_Unload pTolk_Unload;
static pfnTolk_TrySAPI pTolk_TrySAPI;
static pfnTolk_PreferSAPI pTolk_PreferSAPI;
static pfnTolk_DetectScreenReader pTolk_DetectScreenReader;
static pfnTolk_HasSpeech pTolk_HasSpeech;
static pfnTolk_HasBraille pTolk_HasBraille;
static pfnTolk_Output pTolk_Output;
static pfnTolk_Speak pTolk_Speak;
static pfnTolk_Braille pTolk_Braille;
static pfnTolk_Silence pTolk_Silence;
static pfnTolk_IsLoaded pTolk_IsLoaded;
static pfnTolk_IsSpeaking pTolk_IsSpeaking;

static wchar_t *utf8_to_wide(const char *s) {
    int n = MultiByteToWideChar(CP_UTF8, 0, s, -1, NULL, 0);
    wchar_t *w = (wchar_t *)malloc(n * sizeof(wchar_t));
    if (w) MultiByteToWideChar(CP_UTF8, 0, s, -1, w, n);
    return w;
}

static char *wide_to_utf8(const wchar_t *w) {
    int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, NULL, 0, NULL, NULL);
    char *s = (char *)malloc(n);
    if (s) WideCharToMultiByte(CP_UTF8, 0, w, -1, s, n, NULL, NULL);
    return s;
}

static void ensure_tolk(void) {
    if (g_tolkInit) return;
    if (!pTolk_Load) return;
    proxy_log("ensure_tolk: initializing Tolk\n");
    pTolk_TrySAPI(1);
    pTolk_PreferSAPI(0);
    pTolk_Load();
    g_tolkInit = 1;
    proxy_log("ensure_tolk: done\n");
}

/* Lua-callable Tolk wrappers */
static int lt_load(lua_State *L)    { ensure_tolk(); return 0; }
static int lt_unload(lua_State *L)  { if(pTolk_Unload) pTolk_Unload(); g_tolkInit=0; return 0; }
static int lt_trySAPI(lua_State *L) { if(pTolk_TrySAPI) pTolk_TrySAPI(ORIG_lua_toboolean(L,1)); return 0; }
static int lt_preferSAPI(lua_State *L) { if(pTolk_PreferSAPI) pTolk_PreferSAPI(ORIG_lua_toboolean(L,1)); return 0; }

static int lt_detectScreenReader(lua_State *L) {
    ensure_tolk();
    const wchar_t *name = pTolk_DetectScreenReader ? pTolk_DetectScreenReader() : NULL;
    if (name) { char *u=wide_to_utf8(name); if(u){ORIG_lua_pushstring(L,u);free(u);} else ORIG_lua_pushnil(L); }
    else ORIG_lua_pushnil(L);
    return 1;
}

static int lt_hasSpeech(lua_State *L) { ensure_tolk(); ORIG_lua_pushboolean(L, pTolk_HasSpeech?pTolk_HasSpeech():0); return 1; }
static int lt_hasBraille(lua_State *L) { ensure_tolk(); ORIG_lua_pushboolean(L, pTolk_HasBraille?pTolk_HasBraille():0); return 1; }

/* The dev server's speech log is taken here, at the Tolk boundary: it
   records exactly what reached the screen reader (after TextFilter, the
   speech rule and dedupe), whichever module spoke it. While the dev mute
   is on the line is logged but not spoken, and the call reports success so
   the Lua side behaves as it would unmuted. */
static int lt_output(lua_State *L) {
    size_t len = 0;
    ensure_tolk();
    const char *s = ORIG_luaL_checklstring(L,1,&len);
    int intr = ORIG_lua_toboolean(L,2);
    int r = 0;
    if (g_devEnabled) {
        dev_ring_push(&g_devSpeech, s, len, intr ? DEV_LINE_INTERRUPT : 0);
        if (g_devMuted) { ORIG_lua_pushboolean(L,1); return 1; }
    }
    if (pTolk_Output && s) { wchar_t *w=utf8_to_wide(s); if(w){r=pTolk_Output(w,intr);free(w);} }
    ORIG_lua_pushboolean(L,r); return 1;
}

static int lt_speak(lua_State *L) {
    size_t len = 0;
    ensure_tolk();
    const char *s = ORIG_luaL_checklstring(L,1,&len);
    int intr = ORIG_lua_toboolean(L,2);
    int r = 0;
    if (g_devEnabled) {
        dev_ring_push(&g_devSpeech, s, len, intr ? DEV_LINE_INTERRUPT : 0);
        if (g_devMuted) { ORIG_lua_pushboolean(L,1); return 1; }
    }
    if (pTolk_Speak && s) { wchar_t *w=utf8_to_wide(s); if(w){r=pTolk_Speak(w,intr);free(w);} }
    ORIG_lua_pushboolean(L,r); return 1;
}

static int lt_braille(lua_State *L) {
    ensure_tolk();
    const char *s = ORIG_luaL_checklstring(L,1,NULL);
    int r = 0;
    if (g_devEnabled && g_devMuted) { ORIG_lua_pushboolean(L,1); return 1; }
    if (pTolk_Braille && s) { wchar_t *w=utf8_to_wide(s); if(w){r=pTolk_Braille(w);free(w);} }
    ORIG_lua_pushboolean(L,r); return 1;
}

static int lt_silence(lua_State *L) {
    ensure_tolk();
    if (g_devEnabled && g_devMuted) { ORIG_lua_pushboolean(L,1); return 1; }
    ORIG_lua_pushboolean(L, pTolk_Silence?pTolk_Silence():0); return 1;
}
static int lt_isLoaded(lua_State *L) { ORIG_lua_pushboolean(L, pTolk_IsLoaded?pTolk_IsLoaded():0); return 1; }
static int lt_isSpeaking(lua_State *L) { ensure_tolk(); ORIG_lua_pushboolean(L, pTolk_IsSpeaking?pTolk_IsSpeaking():0); return 1; }

static const luaL_Reg tolk_funcs[] = {
    {"load",lt_load}, {"unload",lt_unload}, {"trySAPI",lt_trySAPI},
    {"preferSAPI",lt_preferSAPI}, {"detectScreenReader",lt_detectScreenReader},
    {"hasSpeech",lt_hasSpeech}, {"hasBraille",lt_hasBraille},
    {"output",lt_output}, {"speak",lt_speak}, {"braille",lt_braille},
    {"silence",lt_silence}, {"isLoaded",lt_isLoaded}, {"isSpeaking",lt_isSpeaking},
    {NULL,NULL}
};

static void register_tolk(lua_State *L) {
    proxy_log("register_tolk: L=%p\n", (void*)L);
    int top = ORIG_lua_gettop(L);
    ORIG_luaL_register(L, "tolk", tolk_funcs);
    ORIG_lua_settop(L, top);
    proxy_log("register_tolk: done\n");
}

/* === GitHub release version check ===
   Background thread fetches the latest release tag from
   github.com/<owner>/<repo>/releases/latest with redirects disabled and
   reads the Location header (302 -> /releases/tag/vX.Y.Z) to recover the
   tag without parsing JSON. Result lives in g_latestVersion / g_versionState
   and is exposed to Lua via civvaccess_shared.get_latest_version(); the
   front-end boot path compares it against the deployed version and speaks
   an out-of-date warning if they differ. The check fails silently on
   network errors -- a player offline or behind a firewall hears nothing,
   which is the intended behaviour. */

#define UPDATE_HOST   L"github.com"
#define UPDATE_PATH   L"/rashadnaqeeb/Civ-V-Access/releases/latest"
#define UPDATE_AGENT  L"CivVAccess-VersionCheck"

static volatile LONG g_versionState = 0; /* 0=pending, 1=ok, 2=failed */
static char g_latestVersion[64] = {0};

/* Pulls the version off the end of a /releases/tag/<tag> URL. Strips a
   leading 'v' / 'V' so "v1.2.3" matches the bare "1.2.3" we deploy via
   versions.json. Truncates at '?' or '#' for query/fragment safety even
   though GitHub's redirect target carries neither today. */
static int parse_tag_from_location(const wchar_t *loc, char *out, size_t outlen) {
    const wchar_t *tag, *p, *end;
    int n;
    tag = wcsstr(loc, L"/tag/");
    if (!tag) return 0;
    p = tag + 5;
    if (*p == L'v' || *p == L'V') p++;
    end = p;
    while (*end && *end != L'?' && *end != L'#') end++;
    if (end == p) return 0;
    n = WideCharToMultiByte(CP_UTF8, 0, p, (int)(end - p),
                            out, (int)outlen - 1, NULL, NULL);
    if (n <= 0) return 0;
    out[n] = '\0';
    return 1;
}

static DWORD WINAPI version_check_thread(LPVOID arg) {
    HINTERNET hSession = NULL, hConnect = NULL, hRequest = NULL;
    DWORD disableRedirects = WINHTTP_DISABLE_REDIRECTS;
    DWORD statusCode = 0;
    DWORD statusSize = sizeof(statusCode);
    wchar_t location[512];
    DWORD locSize = sizeof(location);
    char parsed[64];
    BOOL ok;

    (void)arg;

    hSession = WinHttpOpen(UPDATE_AGENT,
                           WINHTTP_ACCESS_TYPE_DEFAULT_PROXY,
                           WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
    if (!hSession) {
        proxy_log("version_check: WinHttpOpen FAILED err=%lu\n", GetLastError());
        goto fail;
    }

    /* Tighter than the 30s/60s/30s/30s defaults. A version check that hangs
       for a minute is a worse user outcome than one that gives up early --
       the mod still runs, the warning just gets skipped this session. */
    WinHttpSetTimeouts(hSession, 5000, 5000, 5000, 10000);

    hConnect = WinHttpConnect(hSession, UPDATE_HOST,
                              INTERNET_DEFAULT_HTTPS_PORT, 0);
    if (!hConnect) {
        proxy_log("version_check: WinHttpConnect FAILED err=%lu\n", GetLastError());
        goto fail;
    }

    hRequest = WinHttpOpenRequest(hConnect, L"GET", UPDATE_PATH,
                                  NULL, WINHTTP_NO_REFERER,
                                  WINHTTP_DEFAULT_ACCEPT_TYPES,
                                  WINHTTP_FLAG_SECURE);
    if (!hRequest) {
        proxy_log("version_check: WinHttpOpenRequest FAILED err=%lu\n", GetLastError());
        goto fail;
    }

    /* Disable auto-follow so the Location header survives in the response;
       otherwise WinHTTP swallows it and we'd have to parse the HTML body. */
    ok = WinHttpSetOption(hRequest, WINHTTP_OPTION_DISABLE_FEATURE,
                          &disableRedirects, sizeof(disableRedirects));
    if (!ok) {
        proxy_log("version_check: WinHttpSetOption disable redirects FAILED err=%lu\n",
                  GetLastError());
        goto fail;
    }

    ok = WinHttpSendRequest(hRequest, WINHTTP_NO_ADDITIONAL_HEADERS, 0,
                            WINHTTP_NO_REQUEST_DATA, 0, 0, 0);
    if (!ok) {
        proxy_log("version_check: WinHttpSendRequest FAILED err=%lu\n", GetLastError());
        goto fail;
    }

    ok = WinHttpReceiveResponse(hRequest, NULL);
    if (!ok) {
        proxy_log("version_check: WinHttpReceiveResponse FAILED err=%lu\n", GetLastError());
        goto fail;
    }

    ok = WinHttpQueryHeaders(hRequest,
                             WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER,
                             WINHTTP_HEADER_NAME_BY_INDEX,
                             &statusCode, &statusSize, WINHTTP_NO_HEADER_INDEX);
    if (!ok) {
        proxy_log("version_check: query status FAILED err=%lu\n", GetLastError());
        goto fail;
    }
    if (statusCode != 302 && statusCode != 301) {
        proxy_log("version_check: unexpected status=%lu\n", statusCode);
        goto fail;
    }

    ok = WinHttpQueryHeaders(hRequest,
                             WINHTTP_QUERY_LOCATION,
                             WINHTTP_HEADER_NAME_BY_INDEX,
                             location, &locSize, WINHTTP_NO_HEADER_INDEX);
    if (!ok) {
        proxy_log("version_check: query Location FAILED err=%lu\n", GetLastError());
        goto fail;
    }

    if (!parse_tag_from_location(location, parsed, sizeof(parsed))) {
        proxy_log("version_check: parse_tag FAILED loc=%S\n", location);
        goto fail;
    }

    strncpy(g_latestVersion, parsed, sizeof(g_latestVersion) - 1);
    g_latestVersion[sizeof(g_latestVersion) - 1] = '\0';
    /* MemoryBarrier pairs with the read-side barrier in lp_get_latest_version
       so the Lua reader sees a fully-written string before the state flag. */
    MemoryBarrier();
    InterlockedExchange(&g_versionState, 1);
    proxy_log("version_check: latest=%s\n", g_latestVersion);

    if (hRequest) WinHttpCloseHandle(hRequest);
    if (hConnect) WinHttpCloseHandle(hConnect);
    if (hSession) WinHttpCloseHandle(hSession);
    return 0;

fail:
    if (hRequest) WinHttpCloseHandle(hRequest);
    if (hConnect) WinHttpCloseHandle(hConnect);
    if (hSession) WinHttpCloseHandle(hSession);
    InterlockedExchange(&g_versionState, 2);
    return 1;
}

static void start_version_check(void) {
    HANDLE h = CreateThread(NULL, 0, version_check_thread, NULL, 0, NULL);
    if (h) {
        CloseHandle(h);
        proxy_log("start_version_check: thread spawned\n");
    } else {
        proxy_log("start_version_check: CreateThread FAILED err=%lu\n", GetLastError());
    }
}

/* Lua-callable: returns the parsed tag string on success, nil while the
   check is still pending or has failed. The Lua boot sequence polls this
   ~1s after the front-end announce and compares against the deployed
   civvaccess_shared.version. */
static int lp_get_latest_version(lua_State *L) {
    LONG state = g_versionState;
    MemoryBarrier();
    if (state == 1) {
        ORIG_lua_pushstring(L, g_latestVersion);
    } else {
        ORIG_lua_pushnil(L);
    }
    return 1;
}

/* === Keyboard layout detection ===
   Classify the active keyboard into one of four families the mod remaps
   the in-game key cluster against: "qwerty" (default and fallback),
   "azerty" (French / Belgian), "qwertz" (German / Swiss / much of Central
   Europe), or "italian" (QWERTY letters but the OEM punctuation keys
   scrambled the QWERTZ way). Probed empirically through MapVirtualKeyEx so
   no per-locale layout-ID allowlist has to be maintained: the top-left
   letter key (scancode 0x10) emits VK_A on AZERTY and VK_Q on QWERTY, and
   the bottom-left letter key (scancode 0x2C) emits VK_Y on QWERTZ and VK_Z
   on QWERTY. Italian has QWERTY letters, so neither letter probe catches it;
   it is distinguished by the US '/?' position (scancode 0x35) emitting
   VK_OEM_MINUS (the '-' key) instead of VK_OEM_2 -- true on Italian and
   German, but German is already taken by the QWERTZ branch, so among
   QWERTY-letter layouts this uniquely flags Italian. Classification stays
   here -- the only place with the HKL -- while the swap tables and the
   override live in the Lua KeyLayout module, so the remap can be tuned
   without recompiling the DLL. The Lua side reads the result from
   civvaccess_shared.keyboard_profile. */
static char g_keyboardProfile[16] = "qwerty";

static void detect_keyboard_profile(void) {
    HKL hkl = GetKeyboardLayout(0);
    UINT vkTopLeft = MapVirtualKeyExW(0x10, MAPVK_VSC_TO_VK, hkl);
    UINT vkBottomLeft = MapVirtualKeyExW(0x2C, MAPVK_VSC_TO_VK, hkl);
    UINT vkSlash = MapVirtualKeyExW(0x35, MAPVK_VSC_TO_VK, hkl);
    char nameBuf[KL_NAMELENGTH];
    if (vkTopLeft == 'A') {
        strcpy(g_keyboardProfile, "azerty");
    } else if (vkBottomLeft == 'Y') {
        strcpy(g_keyboardProfile, "qwertz");
    } else if (vkSlash == VK_OEM_MINUS) {
        strcpy(g_keyboardProfile, "italian");
    } else {
        strcpy(g_keyboardProfile, "qwerty");
    }
    /* Publish the write before any Lua-state hook on another thread reads
       g_keyboardProfile, matching the barrier discipline g_latestVersion
       uses. In practice the reader is the same thread, but the fence keeps
       the cross-thread contract explicit. */
    MemoryBarrier();
    if (GetKeyboardLayoutNameA(nameBuf)) {
        proxy_log("detect_keyboard_profile: hkl=%p name=%s topLeftVK=0x%02X bottomLeftVK=0x%02X slashVK=0x%02X -> %s\n",
                  (void*)hkl, nameBuf, vkTopLeft, vkBottomLeft, vkSlash, g_keyboardProfile);
    } else {
        proxy_log("detect_keyboard_profile: hkl=%p topLeftVK=0x%02X bottomLeftVK=0x%02X slashVK=0x%02X -> %s (name lookup failed)\n",
                  (void*)hkl, vkTopLeft, vkBottomLeft, vkSlash, g_keyboardProfile);
    }
}

/* Defined with the rest of keep-focus mode, below the audio section it
   reaches into; registered on civvaccess_shared here. */
static int lp_set_keep_focus(lua_State *L);

static void register_civvaccess_shared(lua_State *L) {
    int top = ORIG_lua_gettop(L);
    ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "civvaccess_shared");
    if (ORIG_lua_type(L, -1) != LUA_TNIL) {
        ORIG_lua_settop(L, top);
        return;
    }
    ORIG_lua_settop(L, -2); /* pop nil */
    ORIG_lua_createtable(L, 0, 5);
    ORIG_lua_pushcclosure(L, lp_get_latest_version, 0);
    ORIG_lua_setfield(L, -2, "get_latest_version");
    ORIG_lua_pushcclosure(L, lp_set_keep_focus, 0);
    ORIG_lua_setfield(L, -2, "set_keep_focus");
    ORIG_lua_pushstring(L, g_keyboardProfile);
    ORIG_lua_setfield(L, -2, "keyboard_profile");
    ORIG_lua_setfield(L, LUA_GLOBALSINDEX, "civvaccess_shared");
    ORIG_lua_settop(L, top);
    proxy_log("register_civvaccess_shared: L=%p done\n", (void*)L);
}

/* === Hardware key state ===
   UI.ShiftKeyDown / UI.CtrlKeyDown / UI.AltKeyDown wrap Civ V's FKBInputDevice
   key tracker, which reads from the WM message stream. That stream sees the
   synthesized Shift-release Windows injects around Shift+Numpad presses when
   NumLock is on, so the engine-side wrapper reports Shift = false during the
   numpad keydown even though the player is still physically holding it. We
   route InputRouter.currentModifierMask() through GetAsyncKeyState instead,
   which reads the hardware state and is immune to the synthesized release;
   only the high bit (0x8000) is checked because the low bit is per-process
   "pressed since last call" state shared across all callers and unreliable.
   GetKeyState is the right call for the toggle keys (NumLock / CapsLock /
   ScrollLock) because their toggle state lives in bit 0 of GetKeyState and
   isn't synthesized away. Exposed as civvaccess_keys.* with a Lua-side
   fallback to UI.*KeyDown so an old proxy paired with newer Lua still
   limps along. */

/* g_devInjectedMods is always 0 unless the dev server is posting a chord. */
static int lk_isShiftDown(lua_State *L) {
    ORIG_lua_pushboolean(L, ((GetAsyncKeyState(VK_SHIFT) & 0x8000) || (g_devInjectedMods & 1)) ? 1 : 0);
    return 1;
}

static int lk_isCtrlDown(lua_State *L) {
    ORIG_lua_pushboolean(L, ((GetAsyncKeyState(VK_CONTROL) & 0x8000) || (g_devInjectedMods & 2)) ? 1 : 0);
    return 1;
}

static int lk_isAltDown(lua_State *L) {
    ORIG_lua_pushboolean(L, ((GetAsyncKeyState(VK_MENU) & 0x8000) || (g_devInjectedMods & 4)) ? 1 : 0);
    return 1;
}

static int lk_isNumLockOn(lua_State *L) {
    ORIG_lua_pushboolean(L, (GetKeyState(VK_NUMLOCK) & 1) ? 1 : 0);
    return 1;
}

static const luaL_Reg keys_funcs[] = {
    {"isShiftDown", lk_isShiftDown},
    {"isCtrlDown",  lk_isCtrlDown},
    {"isAltDown",   lk_isAltDown},
    {"isNumLockOn", lk_isNumLockOn},
    {NULL, NULL}
};

static void register_civvaccess_keys(lua_State *L) {
    int top = ORIG_lua_gettop(L);
    ORIG_luaL_register(L, "civvaccess_keys", keys_funcs);
    ORIG_lua_settop(L, top);
    proxy_log("register_civvaccess_keys: L=%p done\n", (void*)L);
}

/* === Audio (miniaudio) ===
   Per-hex terrain cues. Spike surface: audio.load(name) preloads a WAV from
   <gameDir>/Assets/DLC/DLC_CivVAccess/Sounds/<name>.wav and returns an integer
   handle; audio.play(handle) rewinds and plays the preloaded sound. The
   engine is lazy-initialized on first load to keep DllMain free of heavy
   work, and is deliberately NOT uninited on DLL detach -- miniaudio's audio
   thread must not be joined under the loader lock. */

/* Bank capacity. Current consumers: PlotAudio ~20 terrain/feature/crossing
   beds + stingers, Beacons 10 bookmark voices, ScannerBeep 1, BaseMenu's
   menu_wrap + drillable cues. That's ~33 -- 48 leaves room for one or two
   added cues before the bank needs another bump. Cost is static: each slot
   is one ma_sound (a few hundred bytes) plus the AUDIO_BANK_NAME_MAX name
   buffer. */
#define AUDIO_BANK_SIZE      48
#define AUDIO_BANK_NAME_MAX  64

static int             g_audioInit = 0;
static ma_engine       g_audioEngine;
static ma_sound        g_audioBank[AUDIO_BANK_SIZE];
static int             g_audioBankInUse[AUDIO_BANK_SIZE];
static char            g_audioBankName[AUDIO_BANK_SIZE][AUDIO_BANK_NAME_MAX];
static char            g_soundsDir[MAX_PATH];

/* Per-slot shadow of every runtime parameter Lua has pushed onto a bank
   sound since load. The ma_sound objects die with the engine on a
   device-loss rebuild (see audio_recover below); these shadows are what
   lets the rebuild recreate each slot at the same index with the same
   state, so the integer handles Lua stashed in civvaccess_shared stay
   valid and beacons keep their loop marker (their shield against
   cancel_all) and pan (their entire directional meaning). WasPlaying is
   captured at teardown and consumed at restore so looping voices that
   were audible resume; it lives in a static rather than a rebuild local
   so a failed rebuild retried later still knows. */
static int             g_audioBankBeacon[AUDIO_BANK_SIZE];
static int             g_audioBankLoop[AUDIO_BANK_SIZE];
static float           g_audioBankPan[AUDIO_BANK_SIZE];
static float           g_audioBankPitch[AUDIO_BANK_SIZE];
static float           g_audioBankVolume[AUDIO_BANK_SIZE];
static int             g_audioBankWasPlaying[AUDIO_BANK_SIZE];

/* Two-group mixer split.
   g_mainGroup holds non-beacon sounds (PlotAudio's per-hex cues, menu cues,
   ScannerBeep). g_beaconGroup holds the beacon voices. Each group has its
   own volume, driven by audio.set_master_volume and audio.set_beacon_master_
   volume respectively, so the Settings "Beacon volume" slider is a true
   independent fader from the per-hex master rather than a multiplier
   stacked on top of it. The engine master itself is held at 1.0 in normal
   operation and only dropped to 0 on focus loss as a global mute (see
   apply_focus_volume); the user-set volumes live on the groups so a
   focus-gain restores them without an extra round-trip. Both groups are
   initialized lazily inside ensure_audio after the engine is up. */
static ma_sound_group  g_mainGroup;
static ma_sound_group  g_beaconGroup;

/* === Focus-gated global mute ===
   miniaudio runs on its own audio thread, so the engine keeps mixing
   while the game window is alt-tabbed -- the game's own audio pauses
   in that state, so without explicit gating the mod's beacons / cues
   are the only sound left and stay audible until the user comes back.
   Match the game's behaviour by zeroing the engine volume on focus
   loss; restore to 1.0 on regain. User-set fader values live on the
   two sound groups (g_mainGroup, g_beaconGroup) and survive the gate
   untouched.

   Tolk speech is intentionally NOT gated: it goes through the screen
   reader (separate from miniaudio), and the screen reader's contract
   is to keep speaking regardless of which window has focus. A blind
   user who alt-tabs out and back wants speech to keep working in both
   states.

   Implementation: SetWinEventHook(EVENT_SYSTEM_FOREGROUND) delivers a
   callback whenever the foreground window changes. WINEVENT_OUTOFCONTEXT
   queues the events on our process's main message pump (Civ V's main
   thread runs the pump), so the callback runs on the game's main thread
   -- safe to call into miniaudio without further synchronization. */
/* User-set volumes for each mixer group. Stored on the proxy so the
   group volume can be re-pushed after ensure_audio finally creates the
   groups (la_set_*_volume calls before ensure_audio are no-ops; the
   default below carries until VolumeControl.restore / BeaconVolume.
   restore push the persisted values from Lua at in-game boot). 0.1
   mirrors the historic default master so a fresh install with neither
   pref persisted plays at the same level as the old build. */
static float            g_userMainVolume   = 0.1f;
static float            g_userBeaconVolume = 0.1f;
static int              g_isFocused        = 1;
static HWINEVENTHOOK    g_focusHook        = NULL;
/* Keep-focus mode: when set, the game window's deactivation messages are
   swallowed so the engine keeps running and playing audio in the
   background, and the mod's own focus mute below is bypassed to match.
   Default off; the Settings "Keep game running in background" toggle
   drives it at runtime through civvaccess_shared.set_keep_focus, whose
   Lua-side default must mirror this one. Only effective while
   keepfocus_window_usable says the window is a candidate. */
static int              g_keepFocusSpoof   = 0;
/* The subclassed game window (set by keepfocus_try_install, below the
   audio section). Declared here because the usable check needs it. */
static HWND             g_gameWnd          = NULL;
/* Last value keepfocus_window_usable logged, so the log records
   transitions (boot window gaining its caption, a later switch to
   exclusive fullscreen) rather than every evaluation. -1 = never. */
static int              g_keepFocusUsableLogged = -1;

/* Whether the game window is a keep-focus candidate RIGHT NOW. Only
   windowed mode qualifies: in DX9 exclusive fullscreen the device is lost
   on alt-tab regardless of what the window believes, and hiding the
   deactivation would fight the engine's minimize-and-reset path. The
   check keys on WS_CAPTION, which the game's windowed mode has and its
   exclusive fullscreen lacks.

   Evaluated on every use rather than cached at subclass time: the
   subclass installs from the first lua_setfenv, at the very start of
   engine boot, when the window still carries its bare creation style
   (WS_VISIBLE | WS_CLIPSIBLINGS | WS_CLIPCHILDREN, no caption yet) --
   a snapshot taken then said "not usable" for the whole session even in
   windowed mode. The engine also restyles the same HWND on a
   fullscreen / windowed switch in Options without recreating it, so a
   cached answer goes stale in both directions. One GetWindowLongPtr per
   call is cheap enough to pay on each gated message. */
static int keepfocus_window_usable(void) {
    int usable = 0;
    if (g_gameWnd != NULL && IsWindow(g_gameWnd)) {
        LONG style = (LONG)GetWindowLongPtrA(g_gameWnd, GWL_STYLE);
        usable = ((style & WS_CAPTION) == WS_CAPTION) ? 1 : 0;
    }
    if (usable != g_keepFocusUsableLogged) {
        g_keepFocusUsableLogged = usable;
        proxy_log("keepfocus: window usable=%d\n", usable);
    }
    return usable;
}

static int our_window_foreground(void) {
    HWND fg = GetForegroundWindow();
    DWORD fgPid = 0;
    if (fg == NULL) return 0;
    GetWindowThreadProcessId(fg, &fgPid);
    return (fgPid == GetCurrentProcessId()) ? 1 : 0;
}

static void apply_focus_volume(void) {
    if (!g_audioInit) return;
    /* Engine master is 0/1 only -- it's the global mute. The user-set
       per-hex master lives on g_mainGroup; the user-set beacon master
       lives on g_beaconGroup. Both groups keep their volumes across the
       gate so a focus regain restores instantly without recomputing.
       Keep-focus mode bypasses the mute entirely: the whole point of that
       mode is a game that stays alive and audible in the background. The
       dev server's mute silences mod cues along with speech. */
    ma_engine_set_volume(&g_audioEngine,
                         ((g_isFocused || (g_keepFocusSpoof && keepfocus_window_usable()))
                          && !g_devMuted)
                             ? 1.0f : 0.0f);
}

static void CALLBACK focus_event_proc(HWINEVENTHOOK hook, DWORD event,
                                      HWND hwnd, LONG idObject,
                                      LONG idChild, DWORD threadId,
                                      DWORD eventTime) {
    int newFocused;
    (void)hook; (void)hwnd; (void)idObject;
    (void)idChild; (void)threadId; (void)eventTime;
    if (event != EVENT_SYSTEM_FOREGROUND) return;
    newFocused = our_window_foreground();
    if (newFocused == g_isFocused) return;
    g_isFocused = newFocused;
    apply_focus_volume();
    proxy_log("focus_event_proc: focused=%d\n", g_isFocused);
}

static void install_focus_hook(void) {
    if (g_focusHook != NULL) return;
    /* dwProcessId/dwThreadId = 0 listens to all processes' foreground
       transitions, which is what we need: an event about a different
       process becoming foreground is how we learn we lost focus. */
    g_focusHook = SetWinEventHook(
        EVENT_SYSTEM_FOREGROUND, EVENT_SYSTEM_FOREGROUND,
        NULL, focus_event_proc, 0, 0,
        WINEVENT_OUTOFCONTEXT);
    /* Snapshot current foreground at install time so the engine starts
       muted if the game launched into the background (rare but
       possible -- e.g. a launcher overlay grabs focus during boot). */
    g_isFocused = our_window_foreground();
    proxy_log("install_focus_hook: hook=%p focused=%d\n",
              (void*)g_focusHook, g_isFocused);
}

/* === Device-loss recovery ===
   miniaudio's WASAPI backend auto-reroutes when the default output
   device changes, but when the stream dies before the reroute lands
   (device suspended or invalidated -- audio service restart, device
   removed mid-switch), the audio thread exits and the device sits in
   the stopped state forever while ma_sound_start keeps "succeeding"
   against it: every mod cue and beacon goes silent with no error
   anywhere. The notification callback flags that state -- it runs on
   the audio thread, where miniaudio forbids restarting the device --
   and audio_recover, called at the top of every Lua audio entry point
   on the game main thread, repairs it: a plain ma_device_start when
   the device object is still usable, otherwise a full engine rebuild
   that recreates every bank slot in place from the shadows above. */
static volatile int    g_audioDeviceLost = 0;
/* GetTickCount cooldown between failed rebuild attempts, so a device
   that is mid-switch (or genuinely absent) isn't hammered with engine
   reinits on every cursor move. 0 means no cooldown armed. */
static DWORD           g_audioRecoverNotBefore = 0;

static void audio_notification_proc(const ma_device_notification *pNotification) {
    switch (pNotification->type) {
        case ma_device_notification_type_stopped:
            /* We never stop the device ourselves (focus mute is a volume
               gate, not a stop), so any stop means the device is lost. */
            g_audioDeviceLost = 1;
            proxy_log("audio_notification: device stopped, recovery armed\n");
            break;
        case ma_device_notification_type_rerouted:
            proxy_log("audio_notification: device rerouted\n");
            break;
        case ma_device_notification_type_started:
            proxy_log("audio_notification: device started\n");
            break;
        default:
            break;
    }
}

static int ensure_audio(void) {
    ma_engine_config engineConfig;
    ma_result r;
    if (g_audioInit) return 1;
    if (g_soundsDir[0] == 0) {
        proxy_log("ensure_audio: g_soundsDir empty, cannot init\n");
        return 0;
    }
    /* Force stereo output. With NULL config the engine inherits the device's
       channel count, which is normally 2 but isn't guaranteed -- and the
       per-sound panner silently no-ops when its channel count is 1
       (miniaudio source line 51227, ma_panner_process_pcm_frames falls
       through to ma_copy_pcm_frames on the channels==1 branch with a comment
       that "panning has no effect on mono streams"). The panner's channel
       count is taken from the engine_node's output channels, which is taken
       from ma_engine_get_channels(pEngine). Pinning channels=2 here makes
       ma_sound_set_pan reliable across audio device configurations. */
    engineConfig = ma_engine_config_init();
    engineConfig.channels = 2;
    /* Forwarded to the engine's device so device stoppage is observable;
       without it a lost device is a silent failure (see the device-loss
       recovery block above). */
    engineConfig.notificationCallback = audio_notification_proc;
    r = ma_engine_init(&engineConfig, &g_audioEngine);
    if (r != MA_SUCCESS) {
        proxy_log("ensure_audio: ma_engine_init FAILED r=%d\n", (int)r);
        return 0;
    }
    /* Two sibling groups under the engine root. The split is what makes
       the per-hex master and the beacon master fully independent: each
       group's volume scales only the sounds parented to that group. New
       sounds default into g_mainGroup; load_voice_in_beacon_group routes
       beacons into g_beaconGroup instead. If group init ever failed in
       the wild we'd be left with sounds parented to NULL groups; treat
       that as fatal for audio init rather than degrade silently. */
    r = ma_sound_group_init(&g_audioEngine, 0, NULL, &g_mainGroup);
    if (r != MA_SUCCESS) {
        proxy_log("ensure_audio: ma_sound_group_init main FAILED r=%d\n", (int)r);
        ma_engine_uninit(&g_audioEngine);
        return 0;
    }
    r = ma_sound_group_init(&g_audioEngine, 0, NULL, &g_beaconGroup);
    if (r != MA_SUCCESS) {
        proxy_log("ensure_audio: ma_sound_group_init beacon FAILED r=%d\n", (int)r);
        ma_sound_group_uninit(&g_mainGroup);
        ma_engine_uninit(&g_audioEngine);
        return 0;
    }
    /* Seed each group with its current user-set value. la_set_*_volume
       calls between DLL attach and ensure_audio are no-ops, so without
       this push the groups would sit at miniaudio's 1.0 default until
       the first VolumeControl.restore / BeaconVolume.restore reaches us
       from Lua. Pushing now means a focus regain at this moment plays
       at the right level. */
    ma_sound_group_set_volume(&g_mainGroup,   g_userMainVolume);
    ma_sound_group_set_volume(&g_beaconGroup, g_userBeaconVolume);
    g_audioInit = 1;
    /* Install the focus hook now that we have something to gate. The
       hook needs a window message pump to dispatch the OUTOFCONTEXT
       callback; ensure_audio runs from a Lua call (game main thread
       inside the message-pump-driven loop), which is a fine moment. */
    install_focus_hook();
    /* Apply the focus gate so an unfocused launch starts silent. The
       engine master is the 0/1 gate; group volumes already carry the
       user values. */
    apply_focus_volume();
    proxy_log("ensure_audio: engine stereo, main=%.3f beacon=%.3f focused=%d soundsDir=%s\n",
              g_userMainVolume, g_userBeaconVolume, g_isFocused, g_soundsDir);
    return 1;
}

/* Decode <name>.wav into a specific bank slot, parenting the ma_sound
   under pGroup. Shared by fresh allocation (audio_alloc_slot) and the
   device-loss rebuild, which must land each sound back at its original
   index. Returns 0 on success, -1 on failure (path overflow, decode
   failure).

   MA_SOUND_FLAG_NO_SPATIALIZATION is required for ma_sound_set_pan
   to take effect: miniaudio's 3D spatializer is on by default, and
   since both source and listener default to the origin, the
   spatializer washes ma_sound_set_pan's value to zero (the sound
   and listener are co-located). PlotAudio sounds run with pan=0
   (no API caller writes to them), so the only behavioural change
   there is that the same default routing now flows through the
   panner stage instead of the spatializer -- both centered, both
   2D. Beacons need this flag for the pan API to work at all. */
static int audio_init_sound_in_slot(int slot, const char *name, ma_sound_group *pGroup) {
    int n;
    char path[MAX_PATH];
    ma_result r;

    n = _snprintf(path, MAX_PATH - 1, "%s\\%s.wav", g_soundsDir, name);
    if (n < 0 || n >= MAX_PATH) {
        proxy_log("audio_init_sound_in_slot: path overflow name=%s\n", name);
        return -1;
    }
    path[MAX_PATH - 1] = '\0';

    r = ma_sound_init_from_file(&g_audioEngine, path,
                                MA_SOUND_FLAG_DECODE | MA_SOUND_FLAG_NO_SPATIALIZATION,
                                pGroup, NULL,
                                &g_audioBank[slot]);
    if (r != MA_SUCCESS) {
        proxy_log("audio_init_sound_in_slot: ma_sound_init_from_file FAILED name=%s path=%s r=%d\n",
                  name, path, (int)r);
        return -1;
    }
    return 0;
}

/* Tear down the dead engine and rebuild it, recreating every in-use bank
   slot at the same index from its shadows. Only called from audio_recover
   (game main thread) after a device loss that a plain restart couldn't
   fix. On engine-reinit failure the bank stays flagged in-use with dead
   sound objects; that is safe because nothing touches g_audioBank while
   g_audioInit is 0, and the next recover attempt re-enters here. */
static void audio_rebuild(void) {
    int i, restored = 0, lost = 0;

    if (g_audioInit) {
        /* Remember which looping voices were audible so they resume after
           the rebuild (transient cues are over in under a second and are
           not worth replaying). ma_sound playback state is engine-side,
           so it reads fine even with the device dead. */
        for (i = 0; i < AUDIO_BANK_SIZE; i++) {
            if (g_audioBankInUse[i]) {
                if (ma_sound_is_looping(&g_audioBank[i]) && ma_sound_is_playing(&g_audioBank[i])) {
                    g_audioBankWasPlaying[i] = 1;
                }
                ma_sound_uninit(&g_audioBank[i]);
            }
        }
        ma_sound_group_uninit(&g_beaconGroup);
        ma_sound_group_uninit(&g_mainGroup);
        ma_engine_uninit(&g_audioEngine);
        g_audioInit = 0;
    }

    /* ensure_audio re-seeds the group volumes from g_userMainVolume /
       g_userBeaconVolume and re-applies the focus gate, so only per-sound
       state needs restoring below. The teardown above fires a stopped
       notification of its own; harmless, since g_audioDeviceLost is
       cleared by our caller only after this succeeds. */
    if (!ensure_audio()) {
        proxy_log("audio_rebuild: engine reinit failed, will retry\n");
        return;
    }

    for (i = 0; i < AUDIO_BANK_SIZE; i++) {
        if (!g_audioBankInUse[i]) continue;
        if (audio_init_sound_in_slot(i, g_audioBankName[i],
                g_audioBankBeacon[i] ? &g_beaconGroup : &g_mainGroup) < 0) {
            /* Unrecoverable slot: free it so la_play logs invalid-slot
               instead of touching an uninitialized sound. */
            g_audioBankInUse[i] = 0;
            lost++;
            continue;
        }
        ma_sound_set_volume(&g_audioBank[i], g_audioBankVolume[i]);
        ma_sound_set_pan(&g_audioBank[i], g_audioBankPan[i]);
        ma_sound_set_pitch(&g_audioBank[i], g_audioBankPitch[i]);
        ma_sound_set_looping(&g_audioBank[i], g_audioBankLoop[i] ? MA_TRUE : MA_FALSE);
        if (g_audioBankWasPlaying[i]) {
            ma_sound_start(&g_audioBank[i]);
            g_audioBankWasPlaying[i] = 0;
        }
        restored++;
    }
    proxy_log("audio_rebuild: restored=%d lost=%d\n", restored, lost);
}

/* The repair entry point, called at the top of every Lua audio function
   so recovery happens on the next thing the player does that makes
   sound. Single-branch no-op in normal operation. Escalates: device
   already running again (WASAPI rerouted it behind our back) -> just
   clear the flag; device object still usable -> restart it in place,
   keeping all sounds and handles; otherwise full rebuild. Runs on the
   game main thread only. */
static void audio_recover(void) {
    ma_device *pDevice;
    DWORD now;

    if (!g_audioDeviceLost) return;
    now = GetTickCount();
    if (g_audioRecoverNotBefore != 0 && (LONG)(now - g_audioRecoverNotBefore) < 0) return;

    if (g_audioInit) {
        pDevice = ma_engine_get_device(&g_audioEngine);
        if (ma_device_get_state(pDevice) == ma_device_state_started) {
            g_audioDeviceLost = 0;
            g_audioRecoverNotBefore = 0;
            proxy_log("audio_recover: device running again on its own\n");
            return;
        }
        if (ma_device_start(pDevice) == MA_SUCCESS) {
            g_audioDeviceLost = 0;
            g_audioRecoverNotBefore = 0;
            proxy_log("audio_recover: device restarted\n");
            return;
        }
        proxy_log("audio_recover: restart failed, rebuilding engine\n");
    }

    audio_rebuild();
    if (g_audioInit) {
        g_audioDeviceLost = 0;
        g_audioRecoverNotBefore = 0;
    } else {
        g_audioRecoverNotBefore = now + 3000;
        if (g_audioRecoverNotBefore == 0) g_audioRecoverNotBefore = 1;
    }
}

/* Allocate a fresh bank slot and decode <name>.wav into it, parenting
   the ma_sound under pGroup. Returns the slot index on success or -1 on
   failure (bank full, path overflow, decode failure). Caller is
   responsible for any name-dedup it wants; this helper always allocates
   a new slot, so beacon voices that share one WAV file can each have
   their own ma_sound and therefore independent pan / pitch / volume.
   pGroup picks the mixer fader the sound feeds into: g_mainGroup for the
   per-hex / menu / scanner cues, g_beaconGroup for the beacon voices. */
static int audio_alloc_slot(const char *name, ma_sound_group *pGroup) {
    int i, slot = -1;

    for (i = 0; i < AUDIO_BANK_SIZE; i++) {
        if (!g_audioBankInUse[i]) { slot = i; break; }
    }
    if (slot < 0) {
        proxy_log("audio_alloc_slot: bank full, name=%s\n", name);
        return -1;
    }

    if (audio_init_sound_in_slot(slot, name, pGroup) < 0) {
        return -1;
    }
    g_audioBankInUse[slot] = 1;
    strncpy(g_audioBankName[slot], name, AUDIO_BANK_NAME_MAX - 1);
    g_audioBankName[slot][AUDIO_BANK_NAME_MAX - 1] = '\0';
    g_audioBankBeacon[slot] = (pGroup == &g_beaconGroup) ? 1 : 0;
    g_audioBankLoop[slot] = 0;
    g_audioBankPan[slot] = 0.0f;
    g_audioBankPitch[slot] = 1.0f;
    g_audioBankVolume[slot] = 1.0f;
    g_audioBankWasPlaying[slot] = 0;
    proxy_log("audio_alloc_slot: name=%s slot=%d group=%s\n",
              name, slot, g_audioBankBeacon[slot] ? "beacon" : "main");
    return slot;
}

static int la_load(lua_State *L) {
    const char *name = ORIG_luaL_checklstring(L, 1, NULL);
    int i, slot;

    /* Recover before ensure_audio: after a failed rebuild g_audioInit is
       0 while dead slots remain flagged in-use, and letting ensure_audio
       init a fresh engine here would let dedup hand out handles to
       uninitialized sounds. Recovery restores those slots first. */
    audio_recover();
    if (!ensure_audio()) { ORIG_lua_pushnil(L); return 1; }

    /* Dedup: repeated loads of the same name return the existing slot so
       callers can freely call audio.load at different points in boot
       (spike + PlotAudio.loadAll + future config menu) without burning
       bank slots or creating multiple decoded copies of the same WAV.
       Beacons want independent voices for one WAV and use load_voice. */
    for (i = 0; i < AUDIO_BANK_SIZE; i++) {
        if (g_audioBankInUse[i] && strcmp(g_audioBankName[i], name) == 0) {
            ORIG_lua_pushinteger(L, i);
            return 1;
        }
    }

    slot = audio_alloc_slot(name, &g_mainGroup);
    if (slot < 0) {
        ORIG_lua_pushnil(L);
        return 1;
    }
    ORIG_lua_pushinteger(L, slot);
    return 1;
}

/* Same as load but never dedups: every call decodes a fresh ma_sound into
   its own slot, even when the WAV file has already been loaded under
   another slot. The point is independent runtime parameters (pan, pitch,
   volume) per voice, which a shared ma_sound cannot give us. Parented
   under g_mainGroup like la_load -- currently no Lua caller uses this
   form (Beacons and ScannerBeep both want the beacon group), kept as a
   clean parallel API for future per-hex voices that want per-instance
   pan / pitch / volume off the dedup table. */
static int la_load_voice(lua_State *L) {
    const char *name = ORIG_luaL_checklstring(L, 1, NULL);
    int slot;
    audio_recover();
    if (!ensure_audio()) { ORIG_lua_pushnil(L); return 1; }
    slot = audio_alloc_slot(name, &g_mainGroup);
    if (slot < 0) {
        ORIG_lua_pushnil(L);
        return 1;
    }
    ORIG_lua_pushinteger(L, slot);
    return 1;
}

/* Beacon-group variant of load_voice. The voice is parented under
   g_beaconGroup so its final amplitude rides the beacon master fader
   instead of the per-hex master. Beacons.loadAll calls this once per
   bookmark slot at in-game boot; ten voices, all reading the same
   beacon.wav. */
static int la_load_voice_in_beacon_group(lua_State *L) {
    const char *name = ORIG_luaL_checklstring(L, 1, NULL);
    int slot;
    audio_recover();
    if (!ensure_audio()) { ORIG_lua_pushnil(L); return 1; }
    slot = audio_alloc_slot(name, &g_beaconGroup);
    if (slot < 0) {
        ORIG_lua_pushnil(L);
        return 1;
    }
    ORIG_lua_pushinteger(L, slot);
    return 1;
}

/* Re-arms a bank slot so the next start fires cleanly regardless of whether
   the sound finished naturally, is currently playing, or has a pending
   future-start scheduled. Stop is a no-op on an already-stopped sound, and
   clearing the start time to 0 (in the past) tells miniaudio "start now" on
   the next ma_sound_start unless a later set_start_time overrides it. */
static void audio_rearm_slot(int slot) {
    ma_sound_stop(&g_audioBank[slot]);
    ma_sound_seek_to_pcm_frame(&g_audioBank[slot], 0);
    ma_sound_set_start_time_in_milliseconds(&g_audioBank[slot], 0);
}

static int la_play(lua_State *L) {
    lua_Integer slot = ORIG_lua_tointeger(L, 1);
    ma_result r;

    audio_recover();
    if (!g_audioInit) return 0;
    if (slot < 0 || slot >= AUDIO_BANK_SIZE || !g_audioBankInUse[slot]) {
        proxy_log("la_play: invalid slot=%d\n", (int)slot);
        return 0;
    }
    audio_rearm_slot((int)slot);
    r = ma_sound_start(&g_audioBank[slot]);
    if (r != MA_SUCCESS) {
        proxy_log("la_play: ma_sound_start FAILED slot=%d r=%d\n",
                  (int)slot, (int)r);
    }
    return 0;
}

static int la_play_delayed(lua_State *L) {
    lua_Integer slot = ORIG_lua_tointeger(L, 1);
    lua_Integer ms   = ORIG_lua_tointeger(L, 2);
    ma_uint64 now;
    ma_result r;

    audio_recover();
    if (!g_audioInit) return 0;
    if (slot < 0 || slot >= AUDIO_BANK_SIZE || !g_audioBankInUse[slot]) {
        proxy_log("la_play_delayed: invalid slot=%d\n", (int)slot);
        return 0;
    }
    if (ms < 0) ms = 0;
    audio_rearm_slot((int)slot);
    now = ma_engine_get_time_in_milliseconds(&g_audioEngine);
    ma_sound_set_start_time_in_milliseconds(&g_audioBank[slot],
                                            now + (ma_uint64)ms);
    r = ma_sound_start(&g_audioBank[slot]);
    if (r != MA_SUCCESS) {
        proxy_log("la_play_delayed: start FAILED slot=%d ms=%d r=%d\n",
                  (int)slot, (int)ms, (int)r);
    }
    return 0;
}

/* Cancels every in-flight transient sound but leaves looping voices
   alone. Looping is the marker for "long-running voice, leave me alone"
   (beacons set it at boot); transient cues like the per-hex terrain
   palette never set it and are stopped here. PlotAudio.emit calls
   cancel_all on every cursor move, so without the looping skip beacon
   voices would be silenced once per cursor step. */
static int la_cancel_all(lua_State *L) {
    int i;
    (void)L;
    audio_recover();
    if (!g_audioInit) return 0;
    for (i = 0; i < AUDIO_BANK_SIZE; i++) {
        if (g_audioBankInUse[i] && !ma_sound_is_looping(&g_audioBank[i])) {
            ma_sound_stop(&g_audioBank[i]);
        }
    }
    return 0;
}

static int la_stop(lua_State *L) {
    lua_Integer slot = ORIG_lua_tointeger(L, 1);
    audio_recover();
    if (!g_audioInit) return 0;
    if (slot < 0 || slot >= AUDIO_BANK_SIZE || !g_audioBankInUse[slot]) {
        proxy_log("la_stop: invalid slot=%d\n", (int)slot);
        return 0;
    }
    ma_sound_stop(&g_audioBank[slot]);
    return 0;
}

static int la_set_loop(lua_State *L) {
    lua_Integer slot = ORIG_lua_tointeger(L, 1);
    int loop = ORIG_lua_toboolean(L, 2);
    audio_recover();
    if (!g_audioInit) return 0;
    if (slot < 0 || slot >= AUDIO_BANK_SIZE || !g_audioBankInUse[slot]) {
        proxy_log("la_set_loop: invalid slot=%d\n", (int)slot);
        return 0;
    }
    g_audioBankLoop[slot] = loop ? 1 : 0;
    ma_sound_set_looping(&g_audioBank[slot], loop ? MA_TRUE : MA_FALSE);
    return 0;
}

/* Stereo pan in [-1, +1]. -1 is full left, 0 centered, +1 full right.
   miniaudio's default pan mode is MA_PAN_MODE_BALANCE which attenuates
   the opposite channel rather than crossfading equal-power; that matches
   the bearing semantics here (a beacon due east is silent in the left
   channel) better than equal-power crossfade would. */
static int la_set_pan(lua_State *L) {
    lua_Integer slot = ORIG_lua_tointeger(L, 1);
    double v = ORIG_lua_tonumber(L, 2);
    audio_recover();
    if (!g_audioInit) return 0;
    if (slot < 0 || slot >= AUDIO_BANK_SIZE || !g_audioBankInUse[slot]) {
        proxy_log("la_set_pan: invalid slot=%d\n", (int)slot);
        return 0;
    }
    if (v < -1.0) v = -1.0;
    if (v > 1.0) v = 1.0;
    g_audioBankPan[slot] = (float)v;
    ma_sound_set_pan(&g_audioBank[slot], (float)v);
    return 0;
}

/* Pitch is the playback-rate multiplier (1.0 = source rate). Lua side
   computes 2^(semitones/12), so a value of 2 plays one octave above the
   source and 0.5 plays one octave below. Upper bound matches load's 4.0
   ceiling on volume -- generous and bounded. Lower bound nonzero
   (0.0625 = -4 octaves) so the rate never collapses to silence. */
static int la_set_pitch(lua_State *L) {
    lua_Integer slot = ORIG_lua_tointeger(L, 1);
    double v = ORIG_lua_tonumber(L, 2);
    audio_recover();
    if (!g_audioInit) return 0;
    if (slot < 0 || slot >= AUDIO_BANK_SIZE || !g_audioBankInUse[slot]) {
        proxy_log("la_set_pitch: invalid slot=%d\n", (int)slot);
        return 0;
    }
    if (v < 0.0625) v = 0.0625;
    if (v > 16.0) v = 16.0;
    g_audioBankPitch[slot] = (float)v;
    ma_sound_set_pitch(&g_audioBank[slot], (float)v);
    return 0;
}

static int la_set_master_volume(lua_State *L) {
    double v = ORIG_lua_tonumber(L, 1);
    if (v < 0.0) v = 0.0;
    if (v > 1.0) v = 1.0;
    /* Per-hex master rides g_mainGroup, completely separate from the
       beacon group. The engine master itself is the focus-mute and is
       not touched here. While unfocused the engine stays at 0; the new
       group value is applied immediately and takes effect at the next
       focus regain (or now, if already focused). */
    g_userMainVolume = (float)v;
    if (g_audioInit) {
        ma_sound_group_set_volume(&g_mainGroup, g_userMainVolume);
    }
    proxy_log("la_set_master_volume: user=%.3f focused=%d audioInit=%d\n",
              v, g_isFocused, g_audioInit);
    return 0;
}

static int la_set_beacon_master_volume(lua_State *L) {
    double v = ORIG_lua_tonumber(L, 1);
    if (v < 0.0) v = 0.0;
    if (v > 1.0) v = 1.0;
    g_userBeaconVolume = (float)v;
    if (g_audioInit) {
        ma_sound_group_set_volume(&g_beaconGroup, g_userBeaconVolume);
    }
    proxy_log("la_set_beacon_master_volume: user=%.3f focused=%d audioInit=%d\n",
              v, g_isFocused, g_audioInit);
    return 0;
}

static int la_set_volume(lua_State *L) {
    lua_Integer slot = ORIG_lua_tointeger(L, 1);
    double v = ORIG_lua_tonumber(L, 2);
    audio_recover();
    if (!g_audioInit) return 0;
    if (slot < 0 || slot >= AUDIO_BANK_SIZE || !g_audioBankInUse[slot]) {
        proxy_log("la_set_volume: invalid slot=%d\n", (int)slot);
        return 0;
    }
    if (v < 0.0) v = 0.0;
    /* Per-sound volume is persistent: set once here, every subsequent
       play of this slot inherits it. Multiplied by the engine master.
       Upper bound permits boost (>1.0) so individual cues can sit louder
       than the rest of the palette without rebalancing every other sound;
       4.0 is a generous +12 dB ceiling, kept to bound the API. */
    if (v > 4.0) v = 4.0;
    g_audioBankVolume[slot] = (float)v;
    ma_sound_set_volume(&g_audioBank[slot], (float)v);
    return 0;
}

static const luaL_Reg audio_funcs[] = {
    {"load",                       la_load},
    {"load_voice",                 la_load_voice},
    {"load_voice_in_beacon_group", la_load_voice_in_beacon_group},
    {"play",                       la_play},
    {"play_delayed",               la_play_delayed},
    {"stop",                       la_stop},
    {"cancel_all",                 la_cancel_all},
    {"set_master_volume",          la_set_master_volume},
    {"set_beacon_master_volume",   la_set_beacon_master_volume},
    {"set_volume",                 la_set_volume},
    {"set_pan",                    la_set_pan},
    {"set_pitch",                  la_set_pitch},
    {"set_loop",                   la_set_loop},
    {NULL, NULL}
};

static void register_audio(lua_State *L) {
    int top = ORIG_lua_gettop(L);
    ORIG_luaL_register(L, "audio", audio_funcs);
    ORIG_lua_settop(L, top);
    proxy_log("register_audio: L=%p done\n", (void*)L);
}

/* === System browser ===
   Opens a URL in the OS default browser via ShellExecute. The Help
   overlay's "More Help" links route here rather than through
   Steam.ActivateGameOverlayToWebPage, whose in-game overlay browser is
   inaccessible to screen readers; ShellExecute("open", url) launches
   whatever the OS has registered for http/https, the surface the player's
   screen reader already drives. Returns true on a successful launch so the
   Lua caller can speak feedback. */
static int lb_open(lua_State *L) {
    const char *url = ORIG_luaL_checklstring(L, 1, NULL);
    int ok = 0;
    if (url) {
        wchar_t *w = utf8_to_wide(url);
        if (w) {
            HINSTANCE r = ShellExecuteW(NULL, L"open", w, NULL, NULL, SW_SHOWNORMAL);
            ok = ((INT_PTR)r > 32);
            if (!ok) proxy_log("lb_open: ShellExecuteW failed (%p) for %s\n", (void*)r, url);
            free(w);
        } else {
            proxy_log("lb_open: utf8_to_wide OOM for %s\n", url);
        }
    }
    ORIG_lua_pushboolean(L, ok);
    return 1;
}

static const luaL_Reg browser_funcs[] = {
    {"open", lb_open},
    {NULL, NULL}
};

static void register_browser(lua_State *L) {
    int top = ORIG_lua_gettop(L);
    ORIG_luaL_register(L, "browser", browser_funcs);
    ORIG_lua_settop(L, top);
    proxy_log("register_browser: L=%p done\n", (void*)L);
}

/* === MCP bridge mailbox ===
   File-RPC endpoint for the external MCP server (tools/mcp/). The server
   writes <dir>\request.txt (atomically: temp then rename); the DLC's
   CivVAccess_Rpc.lua calls rpc.poll() once per frame, runs the whitelisted
   query, and hands the JSON reply to rpc.respond(), which lands atomically
   at <dir>\response.json. Both paths are hardwired here -- Lua supplies
   file contents only, never a path -- so a sandboxed script can at most
   talk to our own mailbox, not the filesystem.

   The mailbox is watched from a dedicated worker thread, never the game
   thread. The Lua side subscribes unconditionally, so before this the
   game thread ran a GetFileAttributesW on a Documents path every frame
   for every player, whether or not anyone was driving the bridge. A stock
   Windows 11 install commonly redirects Documents into OneDrive, where
   that call goes through the cloud-files filter driver and can block for
   seconds when the sync engine stalls. Blocking the game thread there is
   a hard freeze with no recovery, and in multiplayer it stalls every
   other player behind the wedged client. The worker absorbs that stall
   instead: it drains request.txt into a one-slot handoff and rpc.poll()
   only pops that slot under a lock, so no frame ever waits on the disk.

   rpc.respond stays inline on the caller's thread. It runs only after a
   request actually arrived, i.e. only in a session genuinely driving the
   bridge, and keeping it synchronous preserves the real write-success
   return that the Lua side logs on failure. */

#define RPC_MAX_REQUEST (1024 * 1024)
/* Worker cadence. A bridge round trip answers a human-scale assistant
   question, so a quarter second of pickup latency is invisible; the point
   of the interval is that a stalled filesystem call now costs a background
   thread and nothing the player can feel. */
#define RPC_POLL_INTERVAL_MS 250

static wchar_t g_rpcDir[MAX_PATH];
/* 0 = resolving, 1 = usable, -1 = failed. Written once by the worker
   before it polls, read by rpc.respond on the game thread. */
static volatile LONG g_rpcDirState = 0;
/* Init once-guard, and the flag that tells rpc.poll the critical section
   below is live. Separate because the guard is claimed before the section
   exists and the flag is only raised once the worker is actually running. */
static volatile LONG g_rpcWorkerClaimed = 0;
static volatile LONG g_rpcWorkerReady = 0;

/* One-slot handoff, worker -> game thread. The server keeps at most one
   request outstanding, so a newer request replaces an unread older one:
   answering the stale one would spend a frame's work on a reply the server
   has already stopped waiting for. */
static CRITICAL_SECTION g_rpcLock;
static char *g_rpcPending = NULL;
static DWORD g_rpcPendingLen = 0;

static int rpc_dir_resolve(void) {
    wchar_t docs[MAX_PATH];
    int r;
    char *u;
    if (FAILED(SHGetFolderPathW(NULL, CSIDL_PERSONAL, NULL,
                                SHGFP_TYPE_CURRENT, docs))) {
        proxy_log("rpc_dir_resolve: SHGetFolderPathW(CSIDL_PERSONAL) failed\n");
        return 0;
    }
    _snwprintf(g_rpcDir, MAX_PATH - 1,
               L"%s\\My Games\\Sid Meier's Civilization 5\\CivVAccess\\rpc",
               docs);
    g_rpcDir[MAX_PATH - 1] = 0;
    r = SHCreateDirectoryExW(NULL, g_rpcDir, NULL);
    if (r != ERROR_SUCCESS && r != ERROR_ALREADY_EXISTS && r != ERROR_FILE_EXISTS) {
        proxy_log("rpc_dir_resolve: SHCreateDirectoryExW failed (%d)\n", r);
        return 0;
    }
    u = wide_to_utf8(g_rpcDir);
    if (u) { proxy_log("rpc_dir_resolve: mailbox at %s\n", u); free(u); }
    return 1;
}

/* Worker-thread body of one mailbox pass. Every filesystem call the bridge
   makes on the read side lives here. */
static void rpc_drain_request(void) {
    wchar_t reqPath[MAX_PATH];
    HANDLE h;
    DWORD size, got;
    char *buf, *stale;

    _snwprintf(reqPath, MAX_PATH - 1, L"%s\\request.txt", g_rpcDir);
    reqPath[MAX_PATH - 1] = 0;
    /* Cheap check first: no request pending is the overwhelmingly common
       case, and this is the call that can stall on a cloud-backed
       Documents folder -- which is exactly why it runs off the game
       thread. */
    if (GetFileAttributesW(reqPath) == INVALID_FILE_ATTRIBUTES) return;
    /* Exclusive open: if the server is mid-rename we miss this pass and
       pick the request up on the next. */
    h = CreateFileW(reqPath, GENERIC_READ, 0, NULL, OPEN_EXISTING,
                    FILE_ATTRIBUTE_NORMAL, NULL);
    if (h == INVALID_HANDLE_VALUE) return;
    size = GetFileSize(h, NULL);
    if (size == INVALID_FILE_SIZE || size > RPC_MAX_REQUEST) {
        proxy_log("rpc_drain_request: bad request size %lu\n", (unsigned long)size);
        CloseHandle(h);
        DeleteFileW(reqPath);
        return;
    }
    buf = (char *)malloc(size + 1);
    if (!buf) {
        proxy_log("rpc_drain_request: malloc(%lu) failed\n", (unsigned long)size);
        CloseHandle(h);
        return;
    }
    got = 0;
    if (!ReadFile(h, buf, size, &got, NULL) || got != size) {
        proxy_log("rpc_drain_request: ReadFile failed (%lu of %lu, err=%lu)\n",
                  (unsigned long)got, (unsigned long)size, GetLastError());
        CloseHandle(h);
        free(buf);
        DeleteFileW(reqPath);
        return;
    }
    CloseHandle(h);
    DeleteFileW(reqPath);

    EnterCriticalSection(&g_rpcLock);
    stale = g_rpcPending;
    g_rpcPending = buf;
    g_rpcPendingLen = got;
    LeaveCriticalSection(&g_rpcLock);
    if (stale) {
        proxy_log("rpc_drain_request: replaced an unread request "
                  "(no in-game context polled it)\n");
        free(stale);
    }
}

/* Runs for the life of the process; the proxy has no unload path (it is
   lua51_Win32.dll, resident until exit) so there is nothing to tear down. */
static DWORD WINAPI rpc_worker_thread(LPVOID arg) {
    (void)arg;
    if (!rpc_dir_resolve()) {
        InterlockedExchange(&g_rpcDirState, -1);
        proxy_log("rpc_worker: mailbox unavailable; MCP bridge disabled this session\n");
        return 1;
    }
    InterlockedExchange(&g_rpcDirState, 1);
    for (;;) {
        rpc_drain_request();
        Sleep(RPC_POLL_INTERVAL_MS);
    }
}

static void rpc_start_worker(void) {
    HANDLE h;
    /* register_rpc runs on whichever engine thread creates a Lua state, and
       runs again for every later state, so claim the init exactly once. */
    if (InterlockedCompareExchange(&g_rpcWorkerClaimed, 1, 0) != 0) return;
    InitializeCriticalSection(&g_rpcLock);
    h = CreateThread(NULL, 0, rpc_worker_thread, NULL, 0, NULL);
    if (h) {
        CloseHandle(h);
        InterlockedExchange(&g_rpcWorkerReady, 1);
        proxy_log("rpc_start_worker: mailbox poller spawned\n");
    } else {
        /* g_rpcWorkerReady stays 0, so rpc.poll never touches the lock and
           the bridge is simply inert for the session. */
        proxy_log("rpc_start_worker: CreateThread FAILED err=%lu; "
                  "MCP bridge disabled this session\n", GetLastError());
    }
}

/* rpc.poll() -> request string | nil. Pops the worker's one-slot handoff.
   Touches no files, so a stalled sync filter driver can never freeze the
   game thread here. */
static int lr_poll(lua_State *L) {
    LONG ready;
    char *buf;
    DWORD len;

    ready = g_rpcWorkerReady;
    MemoryBarrier();
    if (!ready) return 0;

    EnterCriticalSection(&g_rpcLock);
    buf = g_rpcPending;
    len = g_rpcPendingLen;
    g_rpcPending = NULL;
    g_rpcPendingLen = 0;
    LeaveCriticalSection(&g_rpcLock);

    if (!buf) return 0;
    ORIG_lua_pushlstring(L, buf, (size_t)len);
    free(buf);
    return 1;
}

/* rpc.respond(text) -> bool. Atomic write via temp + rename so the MCP
   server never observes a half-written response. */
static int lr_respond(lua_State *L) {
    size_t len;
    const char *s = ORIG_luaL_checklstring(L, 1, &len);
    wchar_t tmpPath[MAX_PATH], outPath[MAX_PATH];
    HANDLE h;
    DWORD wrote;
    LONG dirState;
    int ok = 0;

    /* Only reachable after poll handed back a request, which means the
       worker resolved the mailbox long before this. */
    dirState = g_rpcDirState;
    MemoryBarrier();
    if (dirState == 1 && s) {
        _snwprintf(tmpPath, MAX_PATH - 1, L"%s\\response.tmp", g_rpcDir);
        tmpPath[MAX_PATH - 1] = 0;
        _snwprintf(outPath, MAX_PATH - 1, L"%s\\response.json", g_rpcDir);
        outPath[MAX_PATH - 1] = 0;
        h = CreateFileW(tmpPath, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS,
                        FILE_ATTRIBUTE_NORMAL, NULL);
        if (h != INVALID_HANDLE_VALUE) {
            wrote = 0;
            ok = WriteFile(h, s, (DWORD)len, &wrote, NULL) && wrote == (DWORD)len;
            CloseHandle(h);
            if (ok) ok = MoveFileExW(tmpPath, outPath, MOVEFILE_REPLACE_EXISTING) != 0;
        }
        if (!ok) {
            proxy_log("lr_respond: write failed (len=%lu err=%lu)\n",
                      (unsigned long)len, GetLastError());
        }
    }
    ORIG_lua_pushboolean(L, ok);
    return 1;
}

static const luaL_Reg rpc_funcs[] = {
    {"poll",    lr_poll},
    {"respond", lr_respond},
    {NULL, NULL}
};

static void register_rpc(lua_State *L) {
    int top = ORIG_lua_gettop(L);
    ORIG_luaL_register(L, "rpc", rpc_funcs);
    ORIG_lua_settop(L, top);
    rpc_start_worker();
    proxy_log("register_rpc: L=%p done\n", (void*)L);
}

/* === Dev server ===
   A debug-only HTTP endpoint on 127.0.0.1 that lets an agent drive and
   inspect the running game: evaluate Lua in a Context's live env, send keys,
   read back what was spoken and what the mod logged, wait for a condition,
   quit. Full reference: docs/llm-docs/dev-server.md.

   Off unless explicitly enabled: an env var CIVVACCESS_DEVSERVER, or a
   marker file CivVAccess_DevServer.enable next to this DLL in the game
   install (a Steam launch does not inherit environment variables, so the
   marker is the usual switch). Neither ships in any package, so a player's
   install never opens a socket, never starts the thread and never sees the
   `devserver` Lua table. Nothing here touches game state on its own; the
   proxy and the DLC's UI Lua are not part of the multiplayer hash, and a
   sighted partner has neither.

   Why HTTP rather than the MCP bridge's file mailbox: the mailbox is the
   player-facing channel, always on, whitelisted and read-only by design,
   with a 250 ms pickup and a single slot on a Documents path that may be
   cloud-synced. A dev loop needs arbitrary Lua, key injection and
   sub-frame round trips from curl or a script, which must never be
   reachable in a player's game. So the two share nothing but the pattern:
   a worker thread owns all blocking I/O and the game thread only pops a
   slot under a lock.

   Threading. One server thread accepts and serves one connection at a
   time. Routes that need nothing from Lua (health, speech, log, lualog,
   mute, forced quit) are answered on that thread. Every other route becomes
   the single pending job; CivVAccess_DevServer.lua pops it from a TickPump
   subscriber with devserver.poll(), runs it on the game thread (possibly
   across several frames), and hands the plain-text reply to
   devserver.respond(). The server thread waits on an event with a timeout;
   a job nobody picked up is withdrawn (503) and a job that overran is
   abandoned (504), after which its late reply is dropped by id. */

#define DEV_DEFAULT_PORT 8774
#define DEV_MAX_HEADER (16 * 1024)
#define DEV_MAX_BODY (1024 * 1024)
/* How long a job may sit unclaimed before the server gives up on Lua: a
   Context with a TickPump runs every frame, so seconds of silence mean no
   pump is installed right now (map generation, a screen without one). */
#define DEV_PICKUP_MS 5000
/* A job Lua has taken is abandoned once Lua has not polled for this long:
   the game thread stopped pumping TickPump (a load started, a screen with no
   pump took over), so the job will not advance and its caller should hear so
   now rather than at the route's full timeout. */
#define DEV_STALL_MS 5000
/* Connections are served on their own threads so the C-side routes answer
   while a Lua job is outstanding; this caps how many run at once. */
#define DEV_MAX_CONNECTIONS 16
#define DEV_JOB_MS 30000

static int g_devPort = DEV_DEFAULT_PORT;
static volatile LONG g_devLastPoll = 0;
static volatile LONG g_devPolls = 0;

typedef struct {
    LONG id;       /* 0 = no job */
    int state;     /* 0 pending, 1 taken by Lua, 2 answered */
    char *route, *query, *body;
    size_t bodyLen;
    char *result;
    size_t resultLen;
    int status;
} dev_job_t;
static CRITICAL_SECTION g_devJobLock;
static dev_job_t g_devJob;
static HANDLE g_devJobDone = NULL;
static LONG g_devNextJobId = 0;

/* --- small growable buffer --- */
typedef struct { char *data; size_t len, cap; } dev_buf_t;

static void dev_buf_append(dev_buf_t *b, const char *s, size_t n) {
    if (b->len + n + 1 > b->cap) {
        size_t cap = b->cap ? b->cap : 1024;
        char *p;
        while (b->len + n + 1 > cap) cap *= 2;
        p = (char *)realloc(b->data, cap);
        if (!p) return;
        b->data = p;
        b->cap = cap;
    }
    memcpy(b->data + b->len, s, n);
    b->len += n;
    b->data[b->len] = 0;
}

static void dev_buf_str(dev_buf_t *b, const char *s) { dev_buf_append(b, s, strlen(s)); }

static void dev_buf_printf(dev_buf_t *b, const char *fmt, ...) {
    char tmp[1024];
    int n;
    va_list ap;
    va_start(ap, fmt);
    n = _vsnprintf(tmp, sizeof(tmp) - 1, fmt, ap);
    va_end(ap);
    if (n < 0 || n >= (int)sizeof(tmp) - 1) n = (int)sizeof(tmp) - 1;
    tmp[n] = 0;
    dev_buf_append(b, tmp, (size_t)n);
}

static char *dev_strndup(const char *s, size_t n) {
    char *p = (char *)malloc(n + 1);
    if (p) { memcpy(p, s, n); p[n] = 0; }
    return p;
}

/* --- configuration (DllMain) --- */

/* Marker file contents are optional "key=value" lines: port=NNNN, mute=1.
   The env vars CIVVACCESS_DEVSERVER (1 or a port number) and
   CIVVACCESS_DEV_MUTE=1 do the same for a process launched with them. */
static void dev_init_config(HINSTANCE hinst) {
    char path[MAX_PATH], env[32], *s;
    int startMuted = 0;
    FILE *f;
    DWORD n;

    GetModuleFileNameA(hinst, path, MAX_PATH);
    s = strrchr(path, '\\');
    if (s) strcpy(s + 1, "CivVAccess_DevServer.enable");
    f = fopen(path, "r");
    if (f) {
        char line[128];
        g_devEnabled = 1;
        while (fgets(line, sizeof(line), f)) {
            int v;
            if (sscanf(line, " port = %d", &v) == 1 && v > 0 && v < 65536) g_devPort = v;
            if (sscanf(line, " mute = %d", &v) == 1) startMuted = v ? 1 : 0;
        }
        fclose(f);
        proxy_log("devserver: marker found at %s\n", path);
    }
    n = GetEnvironmentVariableA("CIVVACCESS_DEVSERVER", env, sizeof(env));
    if (n > 0 && n < sizeof(env) && strcmp(env, "0") != 0) {
        int v = atoi(env);
        g_devEnabled = 1;
        if (v > 1 && v < 65536) g_devPort = v;
        proxy_log("devserver: enabled by CIVVACCESS_DEVSERVER=%s\n", env);
    }
    n = GetEnvironmentVariableA("CIVVACCESS_DEV_MUTE", env, sizeof(env));
    if (n > 0 && n < sizeof(env) && strcmp(env, "0") != 0) startMuted = 1;

    if (!g_devEnabled) return;
    g_devStartMs = GetTickCount();
    InitializeCriticalSection(&g_devSpeech.lock);
    InitializeCriticalSection(&g_devLog.lock);
    InitializeCriticalSection(&g_devJobLock);
    g_devJobDone = CreateEventA(NULL, FALSE, FALSE, NULL);
    if (startMuted) InterlockedExchange(&g_devMuted, 1);
    proxy_log("devserver: enabled, port %d, start muted %d\n", g_devPort, startMuted);
}

/* --- query strings --- */

static int dev_hexval(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

/* Percent-decodes in place. '+' stays '+' (key chords use it); spaces
   travel as %20. */
static void dev_url_decode(char *s) {
    char *o = s;
    while (*s) {
        if (*s == '%' && dev_hexval(s[1]) >= 0 && dev_hexval(s[2]) >= 0) {
            *o++ = (char)(dev_hexval(s[1]) * 16 + dev_hexval(s[2]));
            s += 3;
        } else {
            *o++ = *s++;
        }
    }
    *o = 0;
}

static int dev_param(const char *query, const char *name, char *out, size_t outlen) {
    size_t nlen = strlen(name);
    const char *p = query;
    if (!query) return 0;
    while (*p) {
        const char *end = strchr(p, '&');
        size_t seg = end ? (size_t)(end - p) : strlen(p);
        if (seg >= nlen && strncmp(p, name, nlen) == 0 && (seg == nlen || p[nlen] == '=')) {
            size_t vlen = seg > nlen ? seg - nlen - 1 : 0;
            if (vlen >= outlen) vlen = outlen - 1;
            memcpy(out, p + nlen + (seg > nlen ? 1 : 0), vlen);
            out[vlen] = 0;
            dev_url_decode(out);
            return 1;
        }
        if (!end) break;
        p = end + 1;
    }
    return 0;
}

static long dev_param_long(const char *query, const char *name, long dflt) {
    char v[32];
    if (!dev_param(query, name, v, sizeof(v)) || v[0] == 0) return dflt;
    return strtol(v, NULL, 10);
}

/* --- rings --- */

/* Appends "cursor: N" then "i: text" for every line newer than `since`,
   optionally filtered by substring and with per-line detail. Newlines in a
   line are flattened so each entry stays one line. */
static void dev_ring_render(dev_ring_t *r, unsigned since, const char *grep,
                            int detail, dev_buf_t *out, int withCursor) {
    unsigned i, first;
    EnterCriticalSection(&r->lock);
    first = r->next > DEV_RING_SIZE ? r->next - DEV_RING_SIZE : 0;
    if (since > first) first = since;
    if (withCursor) dev_buf_printf(out, "cursor: %u\n", r->next);
    for (i = first; i < r->next; i++) {
        dev_line_t *ln = &r->lines[i % DEV_RING_SIZE];
        char *c;
        size_t start;
        if (!ln->text) continue;
        if (grep && grep[0] && !strstr(ln->text, grep)) continue;
        if (detail) {
            dev_buf_printf(out, "%u +%lums %s: ", i, (unsigned long)ln->ms,
                           (ln->flags & DEV_LINE_INTERRUPT) ? "interrupt" : "queue");
        } else {
            dev_buf_printf(out, "%u: ", i);
        }
        start = out->len;
        dev_buf_str(out, ln->text);
        for (c = out->data + start; c && *c; c++) {
            if (*c == '\n' || *c == '\r') *c = ' ';
        }
        dev_buf_str(out, "\n");
    }
    LeaveCriticalSection(&r->lock);
}

static unsigned dev_ring_next(dev_ring_t *r) {
    unsigned n;
    EnterCriticalSection(&r->lock);
    n = r->next;
    LeaveCriticalSection(&r->lock);
    return n;
}

/* Blocks the server thread (never the game) until the ring has a line
   newer than `since` or waitMs elapses. */
static void dev_ring_wait(dev_ring_t *r, unsigned since, long waitMs) {
    DWORD deadline;
    if (waitMs <= 0) return;
    if (waitMs > 120000) waitMs = 120000;
    deadline = GetTickCount() + (DWORD)waitMs;
    while (dev_ring_next(r) <= since && (LONG)(deadline - GetTickCount()) > 0) Sleep(20);
}

/* --- C-side routes --- */

static void dev_set_muted(int on, const char *why) {
    LONG prev = InterlockedExchange(&g_devMuted, on ? 1 : 0);
    if (prev != (on ? 1 : 0)) {
        InterlockedExchange(&g_devMuteDirty, 1);
        proxy_log("devserver: mute %s (%s)\n", on ? "on" : "off", why);
    }
}

static void dev_route_health(dev_buf_t *out) {
    char path[MAX_PATH];
    LONG lastPoll = g_devLastPoll;
    GetModuleFileNameA(g_hProxyDll, path, MAX_PATH);
    dev_buf_str(out, "ok\n");
    dev_buf_printf(out, "pid: %lu\n", GetCurrentProcessId());
    dev_buf_printf(out, "port: %d\n", g_devPort);
    dev_buf_printf(out, "proxy: %s\n", path);
    dev_buf_printf(out, "uptime ms: %lu\n", (unsigned long)(GetTickCount() - g_devStartMs));
    dev_buf_printf(out, "lua polls: %ld\n", (long)g_devPolls);
    if (g_devPolls > 0) {
        dev_buf_printf(out, "last lua poll ms ago: %lu\n",
                       (unsigned long)(GetTickCount() - (DWORD)lastPoll));
    } else {
        dev_buf_str(out, "last lua poll ms ago: never\n");
    }
    dev_buf_printf(out, "game window: %s\n", g_gameWnd ? "found" : "not found");
    dev_buf_printf(out, "window focused: %s\n", g_isFocused ? "yes" : "no");
    dev_buf_printf(out, "keep focus: %s\n", g_keepFocusSpoof ? "on" : "off");
    dev_buf_printf(out, "speech muted: %s\n", g_devMuted ? "yes" : "no");
    dev_buf_printf(out, "speech cursor: %u\n", dev_ring_next(&g_devSpeech));
    dev_buf_printf(out, "log cursor: %u\n", dev_ring_next(&g_devLog));
}

/* Tail of the engine's Lua.log, which also carries the runtime errors the
   engine catches around Context callbacks (those never pass through the
   mod's Log wrapper). Exists only with LoggingEnabled=1 in config.ini. */
static void dev_route_lualog(const char *query, dev_buf_t *out) {
    wchar_t docs[MAX_PATH], path[MAX_PATH];
    char grep[256];
    long lines = dev_param_long(query, "lines", 100);
    HANDLE h;
    DWORD size, got = 0, readFrom;
    char *buf, *p, *start;
    long count = 0;
    int hasGrep = dev_param(query, "grep", grep, sizeof(grep)) && grep[0];

    if (FAILED(SHGetFolderPathW(NULL, CSIDL_PERSONAL, NULL, SHGFP_TYPE_CURRENT, docs))) {
        dev_buf_str(out, "[error] could not resolve the Documents folder\n");
        return;
    }
    _snwprintf(path, MAX_PATH - 1,
               L"%s\\My Games\\Sid Meier's Civilization 5\\Logs\\Lua.log", docs);
    path[MAX_PATH - 1] = 0;
    h = CreateFileW(path, GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE,
                    NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (h == INVALID_HANDLE_VALUE) {
        dev_buf_str(out, "[error] Lua.log not found (set LoggingEnabled = 1 in config.ini)\n");
        return;
    }
    size = GetFileSize(h, NULL);
    readFrom = size > 4 * 1024 * 1024 ? size - 4 * 1024 * 1024 : 0;
    SetFilePointer(h, (LONG)readFrom, NULL, FILE_BEGIN);
    buf = (char *)malloc(size - readFrom + 1);
    if (!buf) { CloseHandle(h); return; }
    ReadFile(h, buf, size - readFrom, &got, NULL);
    CloseHandle(h);
    buf[got] = 0;
    if (lines <= 0) lines = 100;
    /* Walk back from the end counting matching lines. */
    start = buf;
    for (p = buf + got; p > buf; ) {
        char *ls = p - 1;
        char saved;
        while (ls > buf && ls[-1] != '\n') ls--;
        saved = *p;
        *p = 0;
        if (!hasGrep || strstr(ls, grep)) {
            if (++count > lines) { *p = saved; start = p; break; }
        }
        *p = saved;
        p = ls;
    }
    for (p = start; *p; ) {
        char *e = strchr(p, '\n');
        size_t n = e ? (size_t)(e - p + 1) : strlen(p);
        char saved = p[n];
        p[n] = 0;
        if (!hasGrep || strstr(p, grep)) dev_buf_append(out, p, n);
        p[n] = saved;
        p += n;
    }
    free(buf);
}

/* --- game-thread job handoff --- */

/* Routes served by CivVAccess_DevServer.lua. Anything else is a 404. */
static const char *g_devLuaRoutes[] = {
    "eval", "wait", "state", "keys", "input", "type", "quit", NULL
};

static int dev_is_lua_route(const char *route) {
    int i;
    for (i = 0; g_devLuaRoutes[i]; i++) {
        if (strcmp(route, g_devLuaRoutes[i]) == 0) return 1;
    }
    return 0;
}

static void dev_job_clear_locked(void) {
    free(g_devJob.route); free(g_devJob.query); free(g_devJob.body); free(g_devJob.result);
    memset(&g_devJob, 0, sizeof(g_devJob));
}

/* Hands a job to Lua and blocks until it answers. Returns the HTTP status;
   *out receives the reply text. */
static int dev_run_job(const char *route, const char *query, const char *body,
                       size_t bodyLen, long timeoutMs, dev_buf_t *out) {
    DWORD start = GetTickCount();
    int status = 0;
    LONG id;

    EnterCriticalSection(&g_devJobLock);
    /* One Lua job at a time: the game thread runs requests in order and a
       job may span many frames. A second caller is told so at once. */
    if (g_devJob.id != 0) {
        char busy[64];
        _snprintf(busy, sizeof(busy) - 1, "%s", g_devJob.route ? g_devJob.route : "?");
        busy[sizeof(busy) - 1] = 0;
        LeaveCriticalSection(&g_devJobLock);
        dev_buf_printf(out, "[busy] /%s is still running; retry when it answers.\n", busy);
        return 409;
    }
    dev_job_clear_locked();
    id = ++g_devNextJobId;
    g_devJob.id = id;
    g_devJob.route = _strdup(route);
    g_devJob.query = _strdup(query ? query : "");
    g_devJob.body = dev_strndup(body ? body : "", bodyLen);
    g_devJob.bodyLen = bodyLen;
    ResetEvent(g_devJobDone);
    LeaveCriticalSection(&g_devJobLock);

    for (;;) {
        DWORD elapsed = GetTickCount() - start;
        int state;
        WaitForSingleObject(g_devJobDone, 50);
        EnterCriticalSection(&g_devJobLock);
        state = g_devJob.id == id ? g_devJob.state : -1;
        if (state == 2) {
            status = g_devJob.status;
            dev_buf_append(out, g_devJob.result ? g_devJob.result : "", g_devJob.resultLen);
            dev_job_clear_locked();
            LeaveCriticalSection(&g_devJobLock);
            return status;
        }
        if (state == 0 && elapsed > DEV_PICKUP_MS) {
            dev_job_clear_locked();
            LeaveCriticalSection(&g_devJobLock);
            dev_buf_printf(out, "[no lua] no Context picked the request up within %d ms. "
                                "The mod's Lua only polls while a TickPump is running "
                                "(a mod menu, the map, the load screen); see /health "
                                "for when it last polled.\n", DEV_PICKUP_MS);
            return 503;
        }
        if (state == 1 && g_devPolls > 0 &&
            GetTickCount() - (DWORD)g_devLastPoll > DEV_STALL_MS) {
            dev_job_clear_locked();
            LeaveCriticalSection(&g_devJobLock);
            dev_buf_printf(out, "[stalled] Lua stopped polling for %d ms mid-request "
                                "(a load or a screen without a TickPump?); the request "
                                "was abandoned and Lua drops it when it resumes.\n",
                           DEV_STALL_MS);
            return 503;
        }
        if (elapsed > (DWORD)timeoutMs) {
            dev_job_clear_locked();
            LeaveCriticalSection(&g_devJobLock);
            dev_buf_printf(out, "[timeout] no reply within %ld ms; the request was "
                                "abandoned and a late reply will be dropped.\n", timeoutMs);
            return 504;
        }
        LeaveCriticalSection(&g_devJobLock);
    }
}

/* --- HTTP --- */

static const char *dev_reason(int status) {
    switch (status) {
        case 200: return "OK";
        case 400: return "Bad Request";
        case 404: return "Not Found";
        case 405: return "Method Not Allowed";
        case 409: return "Conflict";
        case 413: return "Payload Too Large";
        case 500: return "Internal Server Error";
        case 503: return "Service Unavailable";
        case 504: return "Gateway Timeout";
        default: return "Status";
    }
}

static void dev_send_all(SOCKET s, const char *data, size_t len) {
    while (len > 0) {
        int n = send(s, data, len > 65536 ? 65536 : (int)len, 0);
        if (n <= 0) return;
        data += n;
        len -= (size_t)n;
    }
}

static void dev_reply(SOCKET s, int status, const char *body, size_t len) {
    char head[256];
    int n = _snprintf(head, sizeof(head) - 1,
                      "HTTP/1.1 %d %s\r\nContent-Type: text/plain; charset=utf-8\r\n"
                      "Content-Length: %lu\r\nConnection: close\r\n\r\n",
                      status, dev_reason(status), (unsigned long)len);
    if (n < 0) n = 0;
    dev_send_all(s, head, (size_t)n);
    dev_send_all(s, body, len);
}

static size_t dev_content_length(const char *headers) {
    const char *p = headers;
    while ((p = strchr(p, '\n')) != NULL) {
        p++;
        if (_strnicmp(p, "Content-Length:", 15) == 0) return (size_t)strtoul(p + 15, NULL, 10);
    }
    return 0;
}

static void dev_serve(SOCKET s) {
    char *req = NULL, *hdrEnd, *method, *target, *sp, *query, *body, *route;
    size_t got = 0, cap = DEV_MAX_HEADER + 1, need, bodyLen;
    int n, status = 200;
    dev_buf_t out = {0};
    DWORD timeout = 10000;
    long waitMs;

    setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, (const char *)&timeout, sizeof(timeout));
    req = (char *)malloc(cap);
    if (!req) return;
    /* Headers. */
    for (;;) {
        n = recv(s, req + got, (int)(cap - 1 - got), 0);
        if (n <= 0) { free(req); return; }
        got += (size_t)n;
        req[got] = 0;
        if ((hdrEnd = strstr(req, "\r\n\r\n")) != NULL) break;
        if (got >= cap - 1) { dev_reply(s, 413, "[413] headers too large\n", 24); free(req); return; }
    }
    bodyLen = dev_content_length(req);
    if (bodyLen > DEV_MAX_BODY) { dev_reply(s, 413, "[413] body too large\n", 21); free(req); return; }
    need = (size_t)(hdrEnd + 4 - req) + bodyLen;
    if (need + 1 > cap) {
        size_t off = (size_t)(hdrEnd - req);
        char *p = (char *)realloc(req, need + 1);
        if (!p) { free(req); return; }
        req = p;
        hdrEnd = req + off;
        cap = need + 1;
    }
    while (got < need) {
        n = recv(s, req + got, (int)(need - got), 0);
        if (n <= 0) break;
        got += (size_t)n;
    }
    req[got] = 0;
    body = hdrEnd + 4;
    bodyLen = got > (size_t)(body - req) ? got - (size_t)(body - req) : 0;
    *hdrEnd = 0;

    /* Request line: METHOD SP TARGET SP VERSION. */
    method = req;
    sp = strchr(method, ' ');
    if (!sp) { dev_reply(s, 400, "[400] bad request line\n", 23); free(req); return; }
    *sp = 0;
    target = sp + 1;
    sp = strchr(target, ' ');
    if (sp) *sp = 0;
    query = strchr(target, '?');
    if (query) *query++ = 0; else query = "";
    route = target;
    while (*route == '/') route++;
    if (route[0] && route[strlen(route) - 1] == '/') route[strlen(route) - 1] = 0;

    /* Any request that drives or inspects the game takes it from the
       player's ears; reading logs and checking health do not. */
    if (strcmp(route, "") != 0 && strcmp(route, "health") != 0 &&
        strcmp(route, "speech") != 0 && strcmp(route, "log") != 0 &&
        strcmp(route, "lualog") != 0 && strcmp(route, "mute") != 0) {
        dev_set_muted(1, route);
    }

    if (route[0] == 0 || strcmp(route, "health") == 0) {
        dev_route_health(&out);
    } else if (strcmp(route, "speech") == 0 || strcmp(route, "log") == 0) {
        dev_ring_t *r = route[0] == 's' ? &g_devSpeech : &g_devLog;
        char grep[256] = "";
        unsigned since = (unsigned)dev_param_long(query, "since", 0);
        dev_param(query, "grep", grep, sizeof(grep));
        dev_ring_wait(r, since, dev_param_long(query, "wait", 0));
        dev_ring_render(r, since, grep, (int)dev_param_long(query, "detail", 0), &out, 1);
    } else if (strcmp(route, "lualog") == 0) {
        dev_route_lualog(query, &out);
    } else if (strcmp(route, "mute") == 0) {
        char on[16] = "";
        if (!dev_param(query, "on", on, sizeof(on)) && bodyLen > 0) {
            size_t k = bodyLen < sizeof(on) - 1 ? bodyLen : sizeof(on) - 1;
            memcpy(on, body, k);
            on[k] = 0;
        }
        if (_strnicmp(on, "1", 1) == 0 || _strnicmp(on, "on", 2) == 0 ||
            _strnicmp(on, "yes", 3) == 0 || _strnicmp(on, "true", 4) == 0) {
            dev_set_muted(1, "/mute");
        } else if (_strnicmp(on, "0", 1) == 0 || _strnicmp(on, "off", 3) == 0 ||
                   _strnicmp(on, "no", 2) == 0 || _strnicmp(on, "false", 5) == 0) {
            dev_set_muted(0, "/mute");
        }
        dev_buf_printf(&out, "speech muted: %s\n", g_devMuted ? "yes" : "no");
    } else if (strcmp(route, "quit") == 0 && dev_param_long(query, "force", 0)) {
        dev_buf_str(&out, "terminating\n");
        dev_reply(s, 200, out.data, out.len);
        closesocket(s);
        proxy_log("devserver: /quit?force=1, terminating the process\n");
        TerminateProcess(GetCurrentProcess(), 0);
    } else if (dev_is_lua_route(route)) {
        waitMs = DEV_JOB_MS;
        if (strcmp(route, "wait") == 0) waitMs = dev_param_long(query, "timeout", 10000) + 10000;
        if (strcmp(route, "input") == 0 || strcmp(route, "type") == 0) waitMs = 120000;
        status = dev_run_job(route, query, body, bodyLen, waitMs, &out);
    } else {
        status = 404;
        dev_buf_printf(&out, "[404] %s /%s\nroutes: health speech log lualog mute "
                             "eval wait state keys input type quit\n", method, route);
    }
    dev_reply(s, status, out.data ? out.data : "", out.len);
    free(out.data);
    free(req);
}

static volatile LONG g_devConnections = 0;

static DWORD WINAPI dev_conn_thread(LPVOID arg) {
    SOCKET c = (SOCKET)arg;
    dev_serve(c);
    closesocket(c);
    InterlockedDecrement(&g_devConnections);
    return 0;
}

static DWORD WINAPI dev_server_thread(LPVOID arg) {
    WSADATA wsa;
    SOCKET ls;
    HANDLE h;
    struct sockaddr_in addr;
    (void)arg;
    if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) {
        proxy_log("devserver: WSAStartup failed\n");
        return 1;
    }
    ls = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (ls == INVALID_SOCKET) {
        proxy_log("devserver: socket failed err=%d\n", WSAGetLastError());
        return 1;
    }
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_port = htons((u_short)g_devPort);
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    if (bind(ls, (struct sockaddr *)&addr, sizeof(addr)) != 0 || listen(ls, 8) != 0) {
        proxy_log("devserver: bind/listen on 127.0.0.1:%d failed err=%d "
                  "(another game instance?)\n", g_devPort, WSAGetLastError());
        closesocket(ls);
        return 1;
    }
    proxy_log("devserver: listening on 127.0.0.1:%d\n", g_devPort);
    for (;;) {
        SOCKET c = accept(ls, NULL, NULL);
        if (c == INVALID_SOCKET) { Sleep(100); continue; }
        if (InterlockedIncrement(&g_devConnections) > DEV_MAX_CONNECTIONS) {
            InterlockedDecrement(&g_devConnections);
            dev_reply(c, 503, "[busy] too many open connections\n", 34);
            closesocket(c);
            continue;
        }
        h = CreateThread(NULL, 0, dev_conn_thread, (LPVOID)c, 0, NULL);
        if (h) {
            CloseHandle(h);
        } else {
            InterlockedDecrement(&g_devConnections);
            proxy_log("devserver: connection thread FAILED err=%lu\n", GetLastError());
            closesocket(c);
        }
    }
}

static void dev_start_server(void) {
    static volatile LONG claimed = 0;
    HANDLE h;
    if (!g_devEnabled) return;
    if (InterlockedCompareExchange(&claimed, 1, 0) != 0) return;
    h = CreateThread(NULL, 0, dev_server_thread, NULL, 0, NULL);
    if (h) CloseHandle(h);
    else proxy_log("devserver: CreateThread FAILED err=%lu\n", GetLastError());
}

/* --- Lua binding: the `devserver` table (registered only when enabled) --- */

typedef void (__cdecl *pfn_lua_getfenv)(lua_State *, int);
typedef int (__cdecl *pfn_lua_setfenv_t)(lua_State *, int);
typedef int (__cdecl *pfn_luaL_loadbuffer)(lua_State *, const char *, size_t, const char *);
typedef void (__cdecl *pfn_lua_pushvalue)(lua_State *, int);
typedef void (__cdecl *pfn_lua_insert)(lua_State *, int);
typedef const char * (__cdecl *pfn_lua_tolstring)(lua_State *, int, size_t *);
typedef void (__cdecl *pfn_lua_pushnumber)(lua_State *, double);
#define ORIG_lua_getfenv     ((pfn_lua_getfenv)orig[I_lua_getfenv])
#define ORIG_lua_setfenv     ((pfn_lua_setfenv_t)orig[I_lua_setfenv])
#define ORIG_luaL_loadbuffer ((pfn_luaL_loadbuffer)orig[I_luaL_loadbuffer])
#define ORIG_lua_pushvalue   ((pfn_lua_pushvalue)orig[I_lua_pushvalue])
#define ORIG_lua_insert      ((pfn_lua_insert)orig[I_lua_insert])
#define ORIG_lua_tolstring   ((pfn_lua_tolstring)orig[I_lua_tolstring])
#define ORIG_lua_pushnumber  ((pfn_lua_pushnumber)orig[I_lua_pushnumber])
#define LUA_TTABLE 5

/* devserver.poll() -> id, route, query, body | nothing. Also the game
   thread's heartbeat: it applies a pending mute flip to the audio gate. */
static int ds_poll(lua_State *L) {
    int n = 0;
    InterlockedExchange(&g_devLastPoll, (LONG)GetTickCount());
    InterlockedIncrement(&g_devPolls);
    if (InterlockedExchange(&g_devMuteDirty, 0)) apply_focus_volume();
    EnterCriticalSection(&g_devJobLock);
    if (g_devJob.id != 0 && g_devJob.state == 0) {
        g_devJob.state = 1;
        ORIG_lua_pushinteger(L, g_devJob.id);
        ORIG_lua_pushstring(L, g_devJob.route);
        ORIG_lua_pushstring(L, g_devJob.query);
        ORIG_lua_pushlstring(L, g_devJob.body, g_devJob.bodyLen);
        n = 4;
    }
    LeaveCriticalSection(&g_devJobLock);
    return n;
}

/* devserver.respond(id, status, text) -> bool (false: the server already
   gave up on that request). */
static int ds_respond(lua_State *L) {
    LONG id = (LONG)ORIG_lua_tointeger(L, 1);
    int status = (int)ORIG_lua_tointeger(L, 2);
    size_t len = 0;
    const char *text = ORIG_luaL_checklstring(L, 3, &len);
    int ok = 0;
    EnterCriticalSection(&g_devJobLock);
    if (g_devJob.id == id && g_devJob.state == 1) {
        g_devJob.result = dev_strndup(text, len);
        g_devJob.resultLen = len;
        g_devJob.status = status ? status : 200;
        g_devJob.state = 2;
        ok = 1;
        SetEvent(g_devJobDone);
    }
    LeaveCriticalSection(&g_devJobLock);
    ORIG_lua_pushboolean(L, ok);
    return 1;
}

/* Keys whose physical twin sits on the extended (nav / right-hand) cluster. */
static int dev_vk_extended(UINT vk) {
    return (vk >= VK_PRIOR && vk <= VK_DOWN) || vk == VK_INSERT || vk == VK_DELETE ||
           vk == VK_DIVIDE || vk == VK_RCONTROL || vk == VK_RMENU || vk == VK_NUMLOCK;
}

/* devserver.postKey(vk, down, mods) -> bool. Posts one key edge to the game
   window, marked as injected. The engine reads it from its message queue as
   it would a physical press; Alt chords (and Alt / F10 themselves) travel
   as WM_SYSKEY*, as Windows sends them. */
/* A physical press also changes the window thread's key state, which
   GetKeyState / GetKeyboardState read and TranslateMessage uses to build
   WM_CHAR (Shift for capitals). A posted message changes nothing, so the
   state is set here, on the game thread, as the edge is posted. Only when
   the caller is the window's own thread: SetKeyboardState is per-thread. */
static void dev_set_key_state(UINT vk, int down) {
    BYTE ks[256];
    UINT side = 0;
    if (g_gameWnd == NULL || GetWindowThreadProcessId(g_gameWnd, NULL) != GetCurrentThreadId()) return;
    if (!GetKeyboardState(ks)) return;
    if (vk == VK_SHIFT) side = VK_LSHIFT;
    else if (vk == VK_CONTROL) side = VK_LCONTROL;
    else if (vk == VK_MENU) side = VK_LMENU;
    if (down) {
        ks[vk & 0xFF] |= 0x80;
        if (side) ks[side] |= 0x80;
    } else {
        ks[vk & 0xFF] &= (BYTE)~0x80;
        if (side) ks[side] &= (BYTE)~0x80;
    }
    SetKeyboardState(ks);
}

static int ds_post_key(lua_State *L) {
    UINT vk = (UINT)ORIG_lua_tointeger(L, 1);
    int down = ORIG_lua_toboolean(L, 2);
    int mods = (int)ORIG_lua_tointeger(L, 3);
    int alt = (mods & 4) || vk == VK_MENU;
    UINT scan = MapVirtualKeyA(vk, MAPVK_VK_TO_VSC);
    DWORD lp = 1 | ((scan & 0xFF) << 16) | DEV_INJECT_MARK;
    UINT msg;
    int ok;
    if (dev_vk_extended(vk)) lp |= 1u << 24;
    if (alt) lp |= 1u << 29;
    if (!down) lp |= (1u << 30) | (1u << 31);
    if (alt || vk == VK_F10) msg = down ? WM_SYSKEYDOWN : WM_SYSKEYUP;
    else msg = down ? WM_KEYDOWN : WM_KEYUP;
    dev_set_key_state(vk, down);
    ok = g_gameWnd != NULL && PostMessageW(g_gameWnd, msg, (WPARAM)vk, (LPARAM)lp);
    ORIG_lua_pushboolean(L, ok);
    return 1;
}

/* devserver.injectSeen() -> count of injected key-downs the window
   procedure received, or nil when the window is not subclassed (the count
   cannot be kept). */
static int ds_inject_seen(lua_State *L) {
    if (g_gameWnd == NULL) return 0; /* set only once the subclass is in */
    ORIG_lua_pushnumber(L, (double)g_devInjectSeen);
    return 1;
}

/* devserver.postText(utf8) -> bool. Posts WM_CHAR per UTF-16 unit, for the
   engine's own edit boxes. No key-downs, so the mod's key bindings and
   type-ahead never see these. */
static int ds_post_text(lua_State *L) {
    const char *s = ORIG_luaL_checklstring(L, 1, NULL);
    wchar_t *w = utf8_to_wide(s);
    int ok = g_gameWnd != NULL && w != NULL;
    wchar_t *p;
    if (ok) {
        for (p = w; *p; p++) {
            if (!PostMessageW(g_gameWnd, WM_CHAR, (WPARAM)*p, (LPARAM)(1 | DEV_INJECT_MARK))) ok = 0;
        }
    }
    free(w);
    ORIG_lua_pushboolean(L, ok);
    return 1;
}

static int ds_set_mods(lua_State *L) {
    InterlockedExchange(&g_devInjectedMods, (LONG)ORIG_lua_tointeger(L, 1));
    return 0;
}

/* devserver.envOf(fn) -> the env table of a Lua function. Lets the Lua side
   reach a Context's live env from any closure created in it, with no
   reliance on the sandbox exposing getfenv. */
static int ds_env_of(lua_State *L) {
    ORIG_lua_getfenv(L, 1);
    return 1;
}

/* devserver.load(src, chunkname, env) -> fn | nil, err. Compiles through
   the original loader (skipping the scenario-bootstrap hook) and binds the
   chunk to env, with no reliance on the sandbox exposing loadstring. */
static int ds_load(lua_State *L) {
    size_t len = 0;
    const char *src = ORIG_luaL_checklstring(L, 1, &len);
    const char *name = ORIG_lua_tolstring(L, 2, NULL);
    if (ORIG_luaL_loadbuffer(L, src, len, name ? name : "=devserver") != 0) {
        ORIG_lua_pushnil(L);
        ORIG_lua_insert(L, -2);
        return 2;
    }
    if (ORIG_lua_type(L, 3) == LUA_TTABLE) {
        ORIG_lua_pushvalue(L, 3);
        ORIG_lua_setfenv(L, -2);
    }
    return 1;
}

static int ds_log(lua_State *L) {
    size_t len = 0;
    const char *s = ORIG_luaL_checklstring(L, 1, &len);
    dev_ring_push(&g_devLog, s, len, 0);
    return 0;
}

/* devserver.now() -> wall-clock ms (GetTickCount). */
static int ds_now(lua_State *L) {
    ORIG_lua_pushnumber(L, (double)GetTickCount());
    return 1;
}

/* devserver.speechState() -> cursor, ms since the last spoken line (nil if
   nothing has been spoken yet). */
static int ds_speech_state(lua_State *L) {
    unsigned next;
    DWORD last;
    EnterCriticalSection(&g_devSpeech.lock);
    next = g_devSpeech.next;
    last = g_devSpeech.lastMs;
    LeaveCriticalSection(&g_devSpeech.lock);
    ORIG_lua_pushinteger(L, (lua_Integer)next);
    if (next == 0) ORIG_lua_pushnil(L);
    else ORIG_lua_pushnumber(L, (double)(GetTickCount() - last));
    return 2;
}

/* devserver.speechSince(cursor) -> "i: text\n..." for lines at or after
   cursor (empty string when there are none). */
static int ds_speech_since(lua_State *L) {
    dev_buf_t out = {0};
    dev_ring_render(&g_devSpeech, (unsigned)ORIG_lua_tointeger(L, 1), NULL, 0, &out, 0);
    ORIG_lua_pushlstring(L, out.data ? out.data : "", out.len);
    free(out.data);
    return 1;
}

/* devserver.isPending(id) -> whether the server still waits on job id. Lua
   checks it before stepping a multi-frame job, so a job the server abandoned
   (timeout, stall across a load) stops instead of posting keys late. */
static int ds_is_pending(lua_State *L) {
    LONG id = (LONG)ORIG_lua_tointeger(L, 1);
    int pending;
    EnterCriticalSection(&g_devJobLock);
    pending = g_devJob.id == id && g_devJob.state == 1;
    LeaveCriticalSection(&g_devJobLock);
    ORIG_lua_pushboolean(L, pending);
    return 1;
}

static int ds_is_muted(lua_State *L) {
    ORIG_lua_pushboolean(L, g_devMuted ? 1 : 0);
    return 1;
}

static const luaL_Reg devserver_funcs[] = {
    {"poll",        ds_poll},
    {"respond",     ds_respond},
    {"postKey",     ds_post_key},
    {"postText",    ds_post_text},
    {"setMods",     ds_set_mods},
    {"envOf",       ds_env_of},
    {"load",        ds_load},
    {"log",         ds_log},
    {"now",         ds_now},
    {"speechState", ds_speech_state},
    {"speechSince", ds_speech_since},
    {"isMuted",     ds_is_muted},
    {"isPending",   ds_is_pending},
    {"injectSeen",  ds_inject_seen},
    {NULL, NULL}
};

static void register_devserver(lua_State *L) {
    int top;
    if (!g_devEnabled) return;
    top = ORIG_lua_gettop(L);
    ORIG_luaL_register(L, "devserver", devserver_funcs);
    ORIG_lua_settop(L, top);
    dev_start_server();
    proxy_log("register_devserver: L=%p done\n", (void*)L);
}

/* === Keep-focus mode ===
   Civ V mutes its audio (and, in exclusive fullscreen, pauses outright)
   when its window deactivates. For a blind player total silence is
   indistinguishable from a frozen game, and it defeats working in another
   window while an AI turn runs. Keep-focus mode subclasses the game's
   top-level window and swallows the deactivation messages (WM_ACTIVATE
   inactive, WM_ACTIVATEAPP false, WM_KILLFOCUS), so the engine believes
   it is still foreground: it keeps simulating and keeps its audio up.
   Activation messages always pass through untouched.

   Input safety: the OS only routes keyboard messages to the window that
   really has focus, so a spoofed-but-background game gets no keystrokes
   from Windows. Mouse messages route by cursor position, not focus, so
   those CAN still arrive; g_isFocused (maintained by the
   EVENT_SYSTEM_FOREGROUND hook, which tracks real focus independently of
   the spoof) gates a swallow of all keyboard and mouse input messages
   while the window is not truly foreground.

   Only windowed mode qualifies; keepfocus_window_usable (above, with the
   focus globals) reads the window style live on each gated message
   rather than caching a boot-time answer -- see its comment for why.

   The subclass installs from the lua_setfenv hook -- the engine's main
   thread, the window's own thread -- and re-installs if the engine
   recreates the window (graphics-mode change). */

static WNDPROC g_origWndProc = NULL;
static int     g_wndUnicode = 0;

/* Messages the spoof cares about; the live style check runs only for
   these so the common traffic (paint, timers, ...) pays nothing. */
static int keepfocus_msg_gated(UINT msg) {
    return msg == WM_ACTIVATEAPP || msg == WM_ACTIVATE ||
           msg == WM_KILLFOCUS || msg == WM_NCACTIVATE ||
           (msg >= WM_KEYFIRST && msg <= WM_KEYLAST) ||
           (msg >= WM_MOUSEFIRST && msg <= WM_MOUSELAST);
}

static LRESULT CALLBACK keepfocus_wndproc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    int devInjected = 0;
    if (g_devEnabled) {
        int isKey = (msg == WM_KEYDOWN || msg == WM_SYSKEYDOWN ||
                     msg == WM_KEYUP || msg == WM_SYSKEYUP || msg == WM_CHAR);
        devInjected = isKey && ((DWORD)lp & DEV_INJECT_MARK) != 0;
        if (devInjected && (msg == WM_KEYDOWN || msg == WM_SYSKEYDOWN)) {
            InterlockedIncrement(&g_devInjectSeen);
        }
        /* The player taking the keyboard or mouse back lifts the dev mute.
           Runs before the engine sees the press, so the press's own speech
           is heard. Injected keys carry the mark and never count; the dev
           server injects no mouse input, so any click is physical. */
        if (g_devMuted && !devInjected &&
            (msg == WM_KEYDOWN || msg == WM_SYSKEYDOWN ||
             msg == WM_LBUTTONDOWN || msg == WM_RBUTTONDOWN || msg == WM_MBUTTONDOWN)) {
            InterlockedExchange(&g_devMuted, 0);
            apply_focus_volume();
            proxy_log("devserver: physical input (msg=0x%X wp=0x%X) lifted the mute\n",
                      msg, (unsigned)wp);
        }
    }
    /* A dev-injected key skips the background input guard below: an agent
       drives a game that is deliberately not the foreground window. */
    if (g_keepFocusSpoof && !devInjected && keepfocus_msg_gated(msg) && keepfocus_window_usable()) {
        if (msg == WM_ACTIVATEAPP) {
            proxy_log("keepfocus: WM_ACTIVATEAPP(%d)%s\n", (int)wp,
                      wp == 0 ? " swallowed" : "");
            if (wp == 0) return 0;
        }
        if (msg == WM_ACTIVATE && LOWORD(wp) == WA_INACTIVE) return 0;
        if (msg == WM_KILLFOCUS) return 0;
        if (msg == WM_NCACTIVATE && wp == 0) wp = 1;
        /* Input guard: while the window is not truly foreground, drop all
           keyboard and mouse messages so the "believes it is focused"
           engine cannot react to stray input. Keyboard should never
           arrive in this state anyway; mouse hover/wheel can. */
        if (!g_isFocused &&
            ((msg >= WM_KEYFIRST && msg <= WM_KEYLAST) ||
             (msg >= WM_MOUSEFIRST && msg <= WM_MOUSELAST))) {
            return 0;
        }
    }
    return g_wndUnicode ? CallWindowProcW(g_origWndProc, hwnd, msg, wp, lp)
                        : CallWindowProcA(g_origWndProc, hwnd, msg, wp, lp);
}

/* Runtime toggle for the Settings "Keep game running in background"
   switch, exposed as civvaccess_shared.set_keep_focus(bool). The volume
   gate is re-applied so flipping the toggle also flips the mod-audio
   focus mute without waiting for the next focus transition. */
static int lp_set_keep_focus(lua_State *L) {
    int enabled = ORIG_lua_toboolean(L, 1) ? 1 : 0;
    if (enabled != g_keepFocusSpoof) {
        g_keepFocusSpoof = enabled;
        apply_focus_volume();
        proxy_log("lp_set_keep_focus: %d usable=%d\n", enabled,
                  keepfocus_window_usable());
    }
    return 0;
}

typedef struct { HWND best; int bestArea; } keepfocus_find_wnd_t;

static BOOL CALLBACK keepfocus_find_wnd_cb(HWND hwnd, LPARAM lp) {
    keepfocus_find_wnd_t *f = (keepfocus_find_wnd_t *)lp;
    DWORD pid = 0;
    RECT rc;
    int area;
    GetWindowThreadProcessId(hwnd, &pid);
    if (pid != GetCurrentProcessId()) return TRUE;
    if (!IsWindowVisible(hwnd)) return TRUE;
    if (GetWindow(hwnd, GW_OWNER) != NULL) return TRUE;
    if (!GetClientRect(hwnd, &rc)) return TRUE;
    area = (int)(rc.right - rc.left) * (int)(rc.bottom - rc.top);
    if (area > f->bestArea) { f->best = hwnd; f->bestArea = area; }
    return TRUE;
}

static void keepfocus_try_install(void) {
    keepfocus_find_wnd_t f;
    LONG style;
    char cls[64];
    if (g_origWndProc != NULL) return;
    f.best = NULL;
    f.bestArea = 0;
    EnumWindows(keepfocus_find_wnd_cb, (LPARAM)&f);
    /* Size floor keeps us off splash/utility windows; the game window is
       at least the configured resolution. */
    if (f.best == NULL || f.bestArea < 640 * 480) return;
    g_gameWnd = f.best;
    g_wndUnicode = IsWindowUnicode(g_gameWnd) ? 1 : 0;
    /* Logged for the record only; the keep-focus gate re-reads the style
       live (keepfocus_window_usable), since at this point -- first
       lua_setfenv of the boot -- the window has not been styled yet. */
    style = (LONG)GetWindowLongPtrA(g_gameWnd, GWL_STYLE);
    if (g_wndUnicode) {
        g_origWndProc = (WNDPROC)SetWindowLongPtrW(g_gameWnd, GWLP_WNDPROC,
                                                   (LONG_PTR)keepfocus_wndproc);
    } else {
        g_origWndProc = (WNDPROC)SetWindowLongPtrA(g_gameWnd, GWLP_WNDPROC,
                                                   (LONG_PTR)keepfocus_wndproc);
    }
    if (g_origWndProc == NULL) {
        proxy_log("keepfocus_try_install: SetWindowLongPtr FAILED hwnd=%p err=%lu\n",
                  (void*)g_gameWnd, GetLastError());
        g_gameWnd = NULL;
        return;
    }
    /* The input guard reads g_isFocused, which the foreground event hook
       maintains; normally ensure_audio installs it, but install it here
       too so keep-focus never runs with a stale focus flag. Idempotent. */
    install_focus_hook();
    cls[0] = 0;
    GetClassNameA(g_gameWnd, cls, sizeof(cls));
    proxy_log("keepfocus_try_install: hwnd=%p class=%s unicode=%d style=0x%08lX usable=%d enabled=%d\n",
              (void*)g_gameWnd, cls, g_wndUnicode, (unsigned long)style,
              keepfocus_window_usable(), g_keepFocusSpoof);
}

/* === Hooked exports === */

__declspec(dllexport) lua_State * __cdecl luaL_newstate(void) {
    typedef lua_State * (__cdecl *fn)(void);
    lua_State *L = ((fn)orig[I_luaL_newstate])();
    g_stateCounter++;
    proxy_log("luaL_newstate: L=%p count=%d\n", (void*)L, g_stateCounter);
    return L;
}

__declspec(dllexport) lua_State * __cdecl lua_newstate(lua_Alloc f, void *ud) {
    typedef lua_State * (__cdecl *fn)(lua_Alloc, void *);
    lua_State *L = ((fn)orig[I_lua_newstate])(f, ud);
    g_stateCounter++;
    proxy_log("lua_newstate: L=%p count=%d\n", (void*)L, g_stateCounter);
    return L;
}

__declspec(dllexport) void __cdecl luaL_openlibs(lua_State *L) {
    typedef void (__cdecl *fn)(lua_State *);
    proxy_log("luaL_openlibs: L=%p\n", (void*)L);
    ((fn)orig[I_luaL_openlibs])(L);
    register_tolk(L);
    register_civvaccess_shared(L);
    register_civvaccess_keys(L);
    register_audio(L);
    register_browser(L);
    register_rpc(L);
    register_devserver(L);
    proxy_log("luaL_openlibs: tolk + civvaccess_shared + civvaccess_keys + audio + browser + rpc registered in globals\n");
}

__declspec(dllexport) int __cdecl lua_setfenv(lua_State *L, int index) {
    typedef int (__cdecl *fn)(lua_State *, int);

    /* Keep-focus subclass seat: this hook runs on the engine's main
       thread throughout boot and on every later Context creation, the
       right thread to subclass the game window from. Retries until the
       window exists, and re-installs if the engine recreated the window
       (graphics-mode change destroys the old one, taking the subclass
       with it). */
    if (g_gameWnd != NULL && !IsWindow(g_gameWnd)) {
        proxy_log("lua_setfenv: game window recreated, resubclassing\n");
        g_gameWnd = NULL;
        g_origWndProc = NULL;
    }
    if (g_origWndProc == NULL) keepfocus_try_install();

    /* The env table is at the top of the stack, about to be set.
       Inject our tolk table into it so sandboxed scripts can see it. */
    ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "tolk");
    if (ORIG_lua_type(L, -1) == LUA_TNIL) {
        /* tolk not in globals yet - register it now */
        ORIG_lua_settop(L, -2); /* pop nil */
        register_tolk(L);
        ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "tolk");
    }
    if (ORIG_lua_type(L, -1) != LUA_TNIL) {
        /* Stack: ... env_table tolk_table */
        ORIG_lua_setfield(L, -2, "tolk"); /* env.tolk = tolk, pops tolk */
    } else {
        ORIG_lua_settop(L, -2); /* pop nil */
    }

    /* === civvaccess_shared injection (mirrors tolk) === */
    ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "civvaccess_shared");
    if (ORIG_lua_type(L, -1) == LUA_TNIL) {
        ORIG_lua_settop(L, -2);
        register_civvaccess_shared(L);
        ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "civvaccess_shared");
    }
    if (ORIG_lua_type(L, -1) != LUA_TNIL) {
        ORIG_lua_setfield(L, -2, "civvaccess_shared");
    } else {
        ORIG_lua_settop(L, -2);
    }

    /* === civvaccess_keys injection (mirrors tolk) === */
    ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "civvaccess_keys");
    if (ORIG_lua_type(L, -1) == LUA_TNIL) {
        ORIG_lua_settop(L, -2);
        register_civvaccess_keys(L);
        ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "civvaccess_keys");
    }
    if (ORIG_lua_type(L, -1) != LUA_TNIL) {
        ORIG_lua_setfield(L, -2, "civvaccess_keys");
    } else {
        ORIG_lua_settop(L, -2);
    }

    /* === audio injection (mirrors tolk) === */
    ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "audio");
    if (ORIG_lua_type(L, -1) == LUA_TNIL) {
        ORIG_lua_settop(L, -2);
        register_audio(L);
        ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "audio");
    }
    if (ORIG_lua_type(L, -1) != LUA_TNIL) {
        ORIG_lua_setfield(L, -2, "audio");
    } else {
        ORIG_lua_settop(L, -2);
    }

    /* === browser injection (mirrors tolk) === */
    ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "browser");
    if (ORIG_lua_type(L, -1) == LUA_TNIL) {
        ORIG_lua_settop(L, -2);
        register_browser(L);
        ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "browser");
    }
    if (ORIG_lua_type(L, -1) != LUA_TNIL) {
        ORIG_lua_setfield(L, -2, "browser");
    } else {
        ORIG_lua_settop(L, -2);
    }

    /* === rpc injection (mirrors tolk) === */
    ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "rpc");
    if (ORIG_lua_type(L, -1) == LUA_TNIL) {
        ORIG_lua_settop(L, -2);
        register_rpc(L);
        ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "rpc");
    }
    if (ORIG_lua_type(L, -1) != LUA_TNIL) {
        ORIG_lua_setfield(L, -2, "rpc");
    } else {
        ORIG_lua_settop(L, -2);
    }

    /* === devserver injection (mirrors tolk; only when enabled) === */
    if (g_devEnabled) {
        ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "devserver");
        if (ORIG_lua_type(L, -1) == LUA_TNIL) {
            ORIG_lua_settop(L, -2);
            register_devserver(L);
            ORIG_lua_getfield(L, LUA_GLOBALSINDEX, "devserver");
        }
        if (ORIG_lua_type(L, -1) != LUA_TNIL) {
            ORIG_lua_setfield(L, -2, "devserver");
        } else {
            ORIG_lua_settop(L, -2);
        }
    }

    /* Front-end and in-game bootstrap both happen inside Lua now, via the
       DLC's override of selected base-game UI files (see src/dlc/UI/).
       The proxy's only job in this hook is the tolk / civvaccess_shared /
       audio injection performed above. */

    return ((fn)orig[I_lua_setfenv])(L, index);
}

/* === Scenario screen bootstrap ===
   The mod's copy of a screen such as SocialPolicyPopup is the game's file
   with one include line appended, which loads the screen's accessibility
   wrapper. A scenario that imports its own copy of such a screen into the
   VFS shadows ours, so the line never runs and the screen stays silent:
   Scramble for Africa ships its own SocialPolicyPopup, and Conquest of the
   New World Deluxe its own setup screen and five in-game screens. When the
   game loads one of these known scenario copies, append the same line, so
   the wrapper runs inside the scenario's own screen exactly as it does in
   the game's.

   A screen whose wrapper needs something in place before the screen's own
   code runs also gets a prefix, the way the mod's copy of a setup screen
   starts with ProbeBoot so Start's click handler is captured. The prefix
   shares the chunk's first line, so the line numbers in errors stay those
   of the scenario's file. An entry can also add text right after an anchor
   in the chunk, on the anchor's own line, the way the mod's copy of a setup
   screen promotes each difficulty entry so the wrapper can select it. If
   the anchor isn't there, the chunk loads without that text.

   Chunk names are matched on their ending, case-insensitively, with '/' read
   as '\'. The game loads its UI chunks through luaL_loadbuffer, named by
   their VFS path (e.g. Assets\DLC\Expansion2\Scenarios\ScrambleAfricaScenario
   \SocialPolicyPopup.lua), and the hook logs each scenario chunk it sees. */

#define NEW_WORLD_DELUXE_UI "\\scenarios\\conquest of the new world deluxe\\ui\\"
#define WRAPPER_INCLUDE(stem) "\r\n-- Civ V Access accessibility mod bootstrap.\r\ninclude(\"" stem "\")\r\n"

typedef struct {
    const char *nameEnd;    /* lowercase, backslash separators */
    const char *prefix;     /* put ahead of the chunk's own text, or NULL */
    const char *anchor;     /* text the insert follows, or NULL */
    const char *insert;     /* added right after the anchor */
    const char *bootstrap;  /* appended after the chunk's own text */
} ScenarioScreen;

static const ScenarioScreen g_scenarioScreens[] = {
    { "\\scenarios\\scrambleafricascenario\\socialpolicypopup.lua",
      NULL, NULL, NULL, WRAPPER_INCLUDE("CivVAccess_SocialPolicyPopupAccess") },
    { NEW_WORLD_DELUXE_UI "newworldscenarioloadscreen.lua",
      "include(\"CivVAccess_ProbeBoot\"); ",
      "DifficultySelected(controlTable, info.ID); end);",
      " g_CivVAccessDifficultyButtons = g_CivVAccessDifficultyButtons or {};"
      " g_CivVAccessDifficultyButtons[info.ID] = controlTable;",
      WRAPPER_INCLUDE("CivVAccess_ScenarioSetupAccess") },
    { NEW_WORLD_DELUXE_UI "socialpolicypopup.lua", NULL, NULL, NULL, WRAPPER_INCLUDE("CivVAccess_SocialPolicyPopupAccess") },
    { NEW_WORLD_DELUXE_UI "choosepantheonpopup.lua", NULL, NULL, NULL, WRAPPER_INCLUDE("CivVAccess_ChoosePantheonPopupAccess") },
    { NEW_WORLD_DELUXE_UI "newerapopup.lua", NULL, NULL, NULL, WRAPPER_INCLUDE("CivVAccess_NewEraPopupAccess") },
    { NEW_WORLD_DELUXE_UI "religionoverview.lua", NULL, NULL, NULL, WRAPPER_INCLUDE("CivVAccess_ReligionOverviewAccess") },
    { NEW_WORLD_DELUXE_UI "victoryprogress.lua", NULL, NULL, NULL, WRAPPER_INCLUDE("CivVAccess_VictoryProgressAccess") },
};

static char lower_path_char(char c) {
    if (c == '/') return '\\';
    if (c >= 'A' && c <= 'Z') return (char)(c - 'A' + 'a');
    return c;
}

static int chunk_name_ends_with(const char *name, const char *end) {
    size_t n = strlen(name);
    size_t e = strlen(end);
    size_t i;
    if (e > n) return 0;
    name += n - e;
    for (i = 0; i < e; i++) {
        if (lower_path_char(name[i]) != end[i]) return 0;
    }
    return 1;
}

static int chunk_name_contains(const char *name, const char *needle) {
    size_t e = strlen(needle);
    size_t i;
    for (; *name != '\0'; name++) {
        for (i = 0; i < e && name[i] != '\0'; i++) {
            if (lower_path_char(name[i]) != needle[i]) break;
        }
        if (i == e) return 1;
    }
    return 0;
}

/* Offset just past the first occurrence of needle in a chunk that isn't
   NUL-terminated, or (size_t)-1 when it doesn't occur. */
static size_t offset_after(const char *buff, size_t sz, const char *needle) {
    size_t n = strlen(needle);
    size_t i;
    if (n == 0 || n > sz) return (size_t)-1;
    for (i = 0; i + n <= sz; i++) {
        if (buff[i] == needle[0] && memcmp(buff + i, needle, n) == 0) return i + n;
    }
    return (size_t)-1;
}

static const ScenarioScreen *scenario_screen_for(const char *chunkname) {
    size_t i;
    if (chunkname == NULL) return NULL;
    for (i = 0; i < sizeof(g_scenarioScreens) / sizeof(g_scenarioScreens[0]); i++) {
        if (chunk_name_ends_with(chunkname, g_scenarioScreens[i].nameEnd)) {
            return &g_scenarioScreens[i];
        }
    }
    return NULL;
}

/* Logs each chunk loaded from a scenario folder, and any SocialPolicyPopup
   wherever it loads from, so the debug log shows the exact name the game
   passed and whether the include went in. */
static void log_scenario_chunk(const char *chunkname, const ScenarioScreen *screen) {
    const char *note = "";
    if (chunkname == NULL) return;
    if (screen == NULL && !chunk_name_contains(chunkname, "\\scenarios\\")
        && !chunk_name_ends_with(chunkname, "\\socialpolicypopup.lua")) {
        return;
    }
    if (screen != NULL) {
        note = screen->prefix != NULL ? " (prefix and wrapper include added)" : " (wrapper include appended)";
    }
    proxy_log("luaL_loadbuffer: %s%s\n", chunkname, note);
}

__declspec(dllexport) int __cdecl luaL_loadbuffer(lua_State *L, const char *buff, size_t sz, const char *name) {
    typedef int (__cdecl *fn)(lua_State *, const char *, size_t, const char *);
    const ScenarioScreen *screen = scenario_screen_for(name);
    size_t pre;
    size_t at = (size_t)-1;
    size_t ins = 0;
    size_t post;
    char *patched;
    int result;

    /* A precompiled chunk starts with ESC; text can't be added to it. */
    if (screen != NULL && sz > 0 && buff[0] == '\033') screen = NULL;
    log_scenario_chunk(name, screen);
    if (screen == NULL) {
        return ((fn)orig[I_luaL_loadbuffer])(L, buff, sz, name);
    }
    pre = screen->prefix != NULL ? strlen(screen->prefix) : 0;
    if (screen->anchor != NULL) {
        at = offset_after(buff, sz, screen->anchor);
        if (at == (size_t)-1) {
            proxy_log("luaL_loadbuffer: anchor not found in %s, loading without the insert\n", name);
        } else {
            ins = strlen(screen->insert);
        }
    }
    post = strlen(screen->bootstrap);
    patched = (char *)malloc(pre + sz + ins + post);
    if (patched == NULL) {
        proxy_log("luaL_loadbuffer: malloc(%lu) failed, %s loads without its wrapper\n",
                  (unsigned long)(pre + sz + ins + post), name);
        return ((fn)orig[I_luaL_loadbuffer])(L, buff, sz, name);
    }
    if (pre > 0) memcpy(patched, screen->prefix, pre);
    if (ins > 0) {
        memcpy(patched + pre, buff, at);
        memcpy(patched + pre + at, screen->insert, ins);
        memcpy(patched + pre + at + ins, buff + at, sz - at);
    } else {
        memcpy(patched + pre, buff, sz);
    }
    memcpy(patched + pre + sz + ins, screen->bootstrap, post);
    result = ((fn)orig[I_luaL_loadbuffer])(L, patched, pre + sz + ins + post, name);
    free(patched);
    return result;
}

/* === DLL Entry === */

BOOL WINAPI DllMain(HINSTANCE hinstDLL, DWORD reason, LPVOID reserved) {
    if (reason == DLL_PROCESS_ATTACH) {
        char path[MAX_PATH];
        int i;
        char *s;

        DisableThreadLibraryCalls(hinstDLL);
        g_hProxyDll = hinstDLL;

        /* Open debug log in same directory as DLL (truncate on launch) */
        GetModuleFileNameA(hinstDLL, path, MAX_PATH);
        s = strrchr(path, '\\');
        if (s) strcpy(s + 1, "proxy_debug.log");
        g_logfile = fopen(path, "w");
        proxy_log("=== Lua proxy DLL loaded ===\n");

        /* Load original Lua DLL */
        GetModuleFileNameA(hinstDLL, path, MAX_PATH);
        s = strrchr(path, '\\');
        if (s) strcpy(s + 1, "lua51_original.dll");
        hOriginal = LoadLibraryA(path);
        if (!hOriginal) {
            proxy_log("FATAL: could not load lua51_original.dll from %s\n", path);
            return FALSE;
        }
        proxy_log("Loaded lua51_original.dll\n");

        for (i = 0; i < I_COUNT; i++) {
            orig[i] = GetProcAddress(hOriginal, export_names[i]);
            if (!orig[i]) {
                proxy_log("FATAL: could not resolve %s\n", export_names[i]);
            }
        }
        proxy_log("Resolved %d Lua API functions\n", I_COUNT);

        /* Resolve sounds directory: <gameDir>\Assets\DLC\DLC_CivVAccess\Sounds.
           The proxy DLL sits in the game install dir (next to lua51_original.dll),
           so strip the DLL filename and append the DLC-relative path. */
        GetModuleFileNameA(hinstDLL, path, MAX_PATH);
        s = strrchr(path, '\\');
        if (s) {
            *(s + 1) = '\0';
            _snprintf(g_soundsDir, MAX_PATH - 1,
                      "%sAssets\\DLC\\DLC_CivVAccess\\Sounds", path);
            g_soundsDir[MAX_PATH - 1] = '\0';
            proxy_log("Sounds dir: %s\n", g_soundsDir);
        }

        /* Load Tolk */
        GetModuleFileNameA(hinstDLL, path, MAX_PATH);
        s = strrchr(path, '\\');
        if (s) strcpy(s + 1, "Tolk.dll");
        hTolk = LoadLibraryA(path);
        if (hTolk) {
            proxy_log("Loaded Tolk.dll\n");
            pTolk_Load = (pfnTolk_Load)GetProcAddress(hTolk, "Tolk_Load");
            pTolk_Unload = (pfnTolk_Unload)GetProcAddress(hTolk, "Tolk_Unload");
            pTolk_TrySAPI = (pfnTolk_TrySAPI)GetProcAddress(hTolk, "Tolk_TrySAPI");
            pTolk_PreferSAPI = (pfnTolk_PreferSAPI)GetProcAddress(hTolk, "Tolk_PreferSAPI");
            pTolk_DetectScreenReader = (pfnTolk_DetectScreenReader)GetProcAddress(hTolk, "Tolk_DetectScreenReader");
            pTolk_HasSpeech = (pfnTolk_HasSpeech)GetProcAddress(hTolk, "Tolk_HasSpeech");
            pTolk_HasBraille = (pfnTolk_HasBraille)GetProcAddress(hTolk, "Tolk_HasBraille");
            pTolk_Output = (pfnTolk_Output)GetProcAddress(hTolk, "Tolk_Output");
            pTolk_Speak = (pfnTolk_Speak)GetProcAddress(hTolk, "Tolk_Speak");
            pTolk_Braille = (pfnTolk_Braille)GetProcAddress(hTolk, "Tolk_Braille");
            pTolk_Silence = (pfnTolk_Silence)GetProcAddress(hTolk, "Tolk_Silence");
            pTolk_IsLoaded = (pfnTolk_IsLoaded)GetProcAddress(hTolk, "Tolk_IsLoaded");
            pTolk_IsSpeaking = (pfnTolk_IsSpeaking)GetProcAddress(hTolk, "Tolk_IsSpeaking");
            proxy_log("Tolk function pointers: Load=%p, Output=%p\n",
                       (void*)pTolk_Load, (void*)pTolk_Output);
        } else {
            proxy_log("ERROR: could not load Tolk.dll from %s\n", path);
        }

        /* Classify the active keyboard layout before any Lua state is
           created, so civvaccess_shared.keyboard_profile is populated the
           first time register_civvaccess_shared runs. */
        detect_keyboard_profile();

        /* Dev server switch (marker file / env var). Only reads config and
           initializes locks; the listener thread starts with the first Lua
           state, outside the loader lock. */
        dev_init_config(hinstDLL);

        /* Kick off the GitHub release check on a background thread. CreateThread
           queues the thread; the actual WinHTTP work runs after DllMain returns
           and the loader lock has been released. */
        start_version_check();

        proxy_log("=== Proxy init complete ===\n");
    }
    else if (reason == DLL_PROCESS_DETACH) {
        /* g_focusHook is deliberately NOT unhooked here. UnhookWinEvent
           acquires a USER32 lock and, with WINEVENT_OUTOFCONTEXT, can
           synchronize with the callback dispatcher; calling it under the
           loader lock risks a circular acquisition. The OS reclaims the
           hook on process exit anyway, so there is no resource to free.
           Same rationale as the audio engine ("deliberately NOT uninited
           on DLL detach" -- see ensure_audio's block comment). */
        if (g_tolkInit && pTolk_Unload) pTolk_Unload();
        if (hTolk) FreeLibrary(hTolk);
        if (hOriginal) FreeLibrary(hOriginal);
        if (g_logfile) { proxy_log("=== Proxy unloading ===\n"); fclose(g_logfile); }
    }
    return TRUE;
}
