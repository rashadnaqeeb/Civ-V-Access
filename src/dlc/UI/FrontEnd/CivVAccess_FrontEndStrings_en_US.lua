-- Mod-authored localized strings, front-end Context.
-- The FrontEnd and InGame skin directories are separate VFS Contexts, so each
-- needs its own strings file with the keys relevant to that Context. The
-- in-game equivalent lives at UI/InGame/CivVAccess_InGameStrings_en_US.lua;
-- some keys are duplicated between the two files because each Context has its
-- own sandboxed CivVAccess_Strings table.
--
-- Translator orientation:
-- - Every string here is spoken by a screen reader (Tolk into SAPI / NVDA /
--   JAWS), never displayed visually. There is no graphical fallback. If a
--   translation is missing or wrong the user has no way to recover, so accuracy
--   matters more than tone.
-- - Strings should read naturally as speech. Avoid emdashes, smart quotes,
--   ellipses, slashes that read as "slash", and decorative punctuation. Plain
--   hyphens, "to", "of", and short clauses are best.
-- - Lead with the distinguishing word. A screen-reader user can interrupt as
--   soon as they have what they need; putting the unique part first lets them
--   move on faster ("warrior, embarked" not "embarked unit, warrior").
-- - Game proper nouns (civilization names, leader names, unit names, building
--   names, technology names, policy names, etc.) come from the base game's
--   own TXT_KEY_* entries and are already localized by Firaxis. They are NOT
--   in this file. Strings here are the connective tissue: state words
--   ("ready", "selected", "disabled"), screen labels ("Main menu"), and
--   composed templates ("{1_Name}, {2_Civ}, {3_Team}").
-- - Format placeholders are positional and explicit: {1_Name}, {2_Cur},
--   {3_Max}. The number is the 1-based argument index; the suffix is a hint
--   for translators about what the substituted value carries. Reorder freely
--   to fit target-language word order; do not change the index numbers.
-- - Plural-form bundles use CLDR keywords (one / few / many / other). Provide
--   the forms required by the target language; the runtime selects via the
--   active locale's PluralRules at format time.
-- - Canonical Civ V terminology for the target locale lives in the base
--   game's own TXT_KEY data, shipped under
--   Sid Meier's Civilization V/Assets/.../GameText/<locale>/*.xml. When a
--   string in this file refers to a Civ V concept (civilization, ally,
--   handicap, scenario, leaderboard, etc.) match the word the base game
--   already uses for that concept in the target locale rather than
--   inventing a fresh translation. This keeps the accessibility layer's
--   vocabulary consistent with the rest of the game the player is
--   already hearing.
-- - Many strings are tail tokens: single words or short phrases like
--   "selected", "ready", "host", "disabled" that get appended after a
--   comma into a larger composed announcement. Source-side these are
--   written in lowercase with no trailing punctuation; preserve that
--   shape in translation. Strings written as full sentences (leading
--   capital, terminal punctuation) are spoken standalone and should stay
--   that shape. In short: match the source's casing and terminal-
--   punctuation pattern exactly.
-- - Be consistent across keys. The same English word should map to the
--   same target word everywhere it appears, even when the keys are
--   scattered across this file. Concept words like "ready", "host",
--   "disabled", "selected" are deliberate vocabulary picks; if the
--   target language has multiple candidate words for one of them, choose
--   one and use it for every occurrence.
-- - Preserve ASCII punctuation and symbols literally: percent signs,
--   parentheses, colons, the slash inside fractions like {1_Cur}/{2_Max},
--   and ASCII digits. These are spoken as-is by Tolk through the screen
--   reader; replacing them with target-locale equivalents (full-width
--   parentheses in CJK, Arabic comma, non-Arabic numerals) can change how
--   the TTS engine pronounces them.
-- - Substituted placeholder values are already-localized strings whose
--   surface form is fixed: nominative case, base-game grammatical gender,
--   singular or plural exactly as the engine produced them. The
--   translator cannot inflect the substituted value or write surrounding
--   text that demands grammatical agreement with it. Choose phrasings
--   that work regardless of the value's case or gender; if no neutral
--   phrasing exists, prefer wording that fails gracefully (mild
--   awkwardness for some values) over wording that is ungrammatical for
--   most values.
-- - Match the base game's register for the target locale. Languages with
--   a polite / familiar split (French tu/vous, German du/Sie, Spanish
--   tu/usted, etc.) have already had that choice made by Firaxis in the
--   base game's TXT keys; use the same register here. Stay consistent
--   across this file's strings.
-- - Keys whose name ends in "_ALT" or "_ALT_<SUFFIX>" (search the file
--   for ICON_*_ALT) are NOT user-facing speech. They are TextFilter
--   dedup targets: when the engine emits "[ICON_*] <some text>" and the
--   icon's primary spoken form would otherwise echo a word in <some
--   text>, an alias matching the start of <some text> drops the icon's
--   speech so the screen reader doesn't read the concept twice (e.g.
--   "combat strength Strength: 50" -> "Strength: 50"). The match is a
--   case-insensitive prefix check against the adjacent text. Therefore
--   the right value per locale is the literal phrase the ENGINE prints
--   in that locale, NOT a translation of the en_US value. Each _ALT key
--   below carries a comment naming the engine TXT_KEY that drives it;
--   grep that TXT_KEY in
--   Assets/Gameplay/XML/NewText/<LOCALE>/CIV5GameTextInfos*.xml (and
--   ..._Objects.xml for specialist titles) and use whatever the engine
--   prints. If the engine's emission already starts with the icon's
--   primary spoken form word-for-word, the alias is dormant in that
--   locale -- "" is fine, the matcher skips empty aliases.
-- - Different keys with identical English values are intentional, not
--   redundant. The unit of identity is "the spot in the UI this string is
--   spoken from", not "the English word that fills it". The same word
--   ("Sort by", "Mods", "Players", "Civilization") appears under multiple
--   screen prefixes because each screen owns its own copy and may want to
--   diverge in some target language. Before adding a new TXT_KEY, check
--   whether the slot you need really is the same screen and same consumer
--   as an existing key (in which case reuse it); if it sits on a different
--   screen or serves a different consumer, give it its own key even if the
--   English value will match.
CivVAccess_Strings = CivVAccess_Strings or {}
-- Spoken once, after the front-end Boot Lua finishes installing handlers, so
-- the user knows the mod attached.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BOOT_FRONTEND"] = "Accessibility mod v{1_Version} ready."
-- Spoken at the main menu, ~1s after the boot announcement, when the
-- proxy's GitHub release check found a tag that doesn't match the
-- deployed version. Silent on a fresh / equal / network-failed check.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UPDATE_AVAILABLE"] = "Your mod is out of date. Please run the installer."
-- Hotseat-mute toggle (Ctrl+Shift+F12). Mirrored from the in-game strings
-- file because the toggle lives in InputRouter, which routes both
-- front-end and in-game dispatch. The pause text speaks before the flag
-- flips so the screen reader hears it; the resume speaks after the flag
-- clears so SpeechPipeline's gate doesn't swallow it.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MUTE_PAUSED"] = "mod paused"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MUTE_RESUMED"] = "mod resumed"
-- Leaderboard pagination buttons. Spoken when the focus lands on the prev /
-- next page control of the friend / global leaderboard sub-screens.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADERBOARD_PREV_PAGE"] = "Previous page"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LEADERBOARD_NEXT_PAGE"] = "Next page"
-- Generic "this control is currently un-clickable" suffix appended to button
-- labels whose engine control reports IsDisabled. See LABEL_DISABLED below
-- for the compositional form ("<label>, disabled").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_BUTTON_DISABLED"] = "disabled"
-- Front-end screen handler display names. Spoken when a screen opens to
-- identify which surface is now active; one entry per Context our front-end
-- handler stack registers a handler for. Many of these mirror the engine's
-- own popup titles but are kept mod-authored so the spoken form can stay
-- short and consistent (the engine's own labels often include "Main Menu -"
-- prefixes or all-caps decoration that read poorly).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MAIN_MENU"] = "Main menu"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_OTHER_MENU"] = "Other"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SINGLE_PLAYER"] = "Single player"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MULTIPLAYER_SELECT"] = "Multiplayer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_EXIT_CONFIRM"] = "Exit game"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LEGAL"] = "Legal notices"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_EULA"] = "End user license agreement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MODS_ERROR"] = "Mod error"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_FRONT_END_POPUP"] = "Notice"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MODS_MENU"] = "Mods"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MODS_SINGLE_PLAYER"] = "Mods single player"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MODS_MULTIPLAYER"] = "Mods multiplayer"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CONTENT_SWITCH"] = "Updating game data"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_WAITING_PLAYERS"] = "Waiting for players"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_JOINING_ROOM"] = "Joining room"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LOBBY"] = "Lobby"
-- StagingRoom. Two tabs (Players / Game Options). SLOT_TYPE relabels the
-- per-slot SlotTypePulldown, whose label in the base UI is purely visual
-- positioning. Delta keys are spoken as remote players change state; each
-- leads with the player name so the distinguishing word comes first. HOST
-- is a tail tag appended to the host's slot summary; READY ditto.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_STAGING_ROOM"] = "Multiplayer staging room"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_PLAYERS_TAB"] = "Players"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_OPTIONS_TAB"] = "Game options"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SLOT_TYPE"] = "Slot type"
-- No engine-side sibling to TXT_KEY_AD_SETUP_CIVILIZATION / HANDICAP for team;
-- base's TeamLabel holds the value ("Team 1") but there's no standalone "Team"
-- label key in CIV5GameTextInfos_FrontEndScreens.xml. Mod-owned.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEAM"] = "Team"
-- TXT_KEY_AD_SETUP_CIVILIZATION is a format string ("Civilizations: {1_count}")
-- whose Locale expansion with no count comes back empty, which then trips
-- BaseMenu.create's required-displayName assertion when the user activates
-- the pulldown. Mod-owned plain label instead.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CIVILIZATION"] = "Civilization"
-- Tail tag on a slot summary when the engine's per-player ready flag is
-- set; humans only (AI slots are always implicitly ready and do not get
-- this tag). HOST is the matching tail tag for the slot whose player
-- owns the lobby.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_READY"] = "ready"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_HOST"] = "host"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_DELTA_STATUS"] = "{1_Name}, {2_Status}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_DELTA_CIV"] = "{1_Name}, {2_Civ}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_DELTA_TEAM"] = "{1_Name}, {2_Team}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_DELTA_HANDICAP"] = "{1_Name}, {2_Handicap}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_DELTA_READY"] = "{1_Name} ready"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_DELTA_UNREADY"] = "{1_Name} not ready"
-- Spoken when the host clears YOUR ready flag (by editing a setting); the
-- player whose own ready toggled off needs telling, since the engine does it
-- silently. Self-toggles are announced by the checkbox and don't use this.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_UNREADY_SELF"] = "You are no longer ready"
-- A remote player arriving in a seat (connection came up). Leaves are spoken
-- by DISCONNECT / KICKED off the engine's disconnect event.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_JOINED"] = "{1_Name} joined"
-- Connection-state tails on a slot summary. Only the exceptional states
-- speak; a healthy connected seat stays quiet. "Not connected" is how a
-- reloaded-save host hears which reserved seats are still empty.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CONN_JOINING"] = "joining"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CONN_NOTCONNECTED"] = "not connected"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_MSG"] = "{1_Name}: {2_Text}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_HOST_MIGRATION"] = "{1_Name} is now the host"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_DISCONNECT"] = "{1_Name} disconnected"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_KICKED"] = "{1_Name} was kicked"
-- The base seat swap (moving into another player's slot, which is how a
-- player takes over a civ in a reloaded save). The screen shows a pending
-- wish only as a glow on the target's swap button. ACCEPT and PENDING are
-- the swap button's label while a wish stands in that direction; REQUESTED
-- is spoken on the press; WANTED when someone's wish for your seat lands;
-- SWAPPED when the move goes through, with the seat you now hold.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_ACCEPT"] = "Accept the seat swap with {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_PENDING"] = "Seat swap requested, waiting for {1_Name}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_REQUESTED"] =
    "Seat swap requested; {1_Name} must also swap to your seat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_WANTED"] = "{1_Name} wants to swap seats with you"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAPPED"] = "Seats swapped. You are now {1_Seat}"
-- Launch countdown. Base runs a 10-second auto-launch timer with a "Game
-- Starts In: N" banner; we speak the intro once, then integer seconds
-- 5 down to 1, then let LaunchGame fire. Cancel text plays if the timer
-- is stopped mid-countdown (e.g., someone un-readies).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_COUNTDOWN_START"] = "Launching in 10 seconds"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_COUNTDOWN_CANCEL"] = "Countdown cancelled"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_COUNTDOWN_TICK"] = "{1_Seconds}"
-- Escape in the staging room leaves the multiplayer game outright. Users
-- habituated to Escape backing out of a sub-menu hit it by reflex, so it is
-- gated behind this confirm; the Back button still leaves directly.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_LEAVE_CONFIRM"] = "Leave the game?"
-- Chat panel: title, tab labels, compose field label, empty-history
-- placeholder, the help-overlay line for the open chord, and the close
-- key-label (Backslash or Escape, mirroring the in-game chat panel since
-- both bindings self-toggle and Esc also pops via escapePops). The
-- backslash key-label (TXT_KEY_CIVVACCESS_HELP_KEY_BACKSLASH) lives next
-- to HELP_KEY_F1 further down.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_PANEL"] = "Chat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_MESSAGES_TAB"] = "Messages"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_COMPOSE_TAB"] = "Compose"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_COMPOSE"] = "Message"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_EMPTY"] = "No messages yet."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_HELP_OPEN"] = "Open chat"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_STAGING_CHAT_HELP_KEY_CLOSE"] = "Backslash or Escape"
-- LekMod civ draft, in the multiplayer staging room. Present only when that
-- mod is running, so these are silent in a normal game. Terms follow LekMod's
-- own vocabulary where a player would say the same word to a teammate: bans,
-- picks, coastal, seasonal, and "draft" for the hand of civilizations a
-- player is dealt. LekMod's own UI is English-only, so these translations are
-- the only localized text in that screen.
--
-- The tab label, then the ban-phase state words that tail a player's seat
-- summary and fill the readiness list.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_TAB"] = "Draft"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_STATUS_READY"] = "bans ready"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_STATUS_CHOOSING"] = "choosing bans"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_STATUS_HOST_CONTROLS"] = "host chooses their bans"
-- Your own bans and dealt civilizations, at the top of the Players tab. The
-- plain form is spoken while there is nothing to list yet; the _VALUE form
-- carries the civilization names.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_YOUR_BANS"] = "Your bans"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_YOUR_BANS_VALUE"] = "Your bans, {1_Civs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_YOUR_HAND"] = "Your draft"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_YOUR_HAND_VALUE"] = "Your draft, {1_Civs}"
-- The same two, inside another player's seat.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_BANS"] = "Bans"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_BANS_VALUE"] = "Bans, {1_Civs}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_HAND"] = "Draft"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_HAND_VALUE"] = "Draft, {1_Civs}"
-- An empty ban slot, and the entry that empties a filled one. Ban slots are
-- interchangeable, so they are not numbered.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_BAN_CHOOSE"] = "Choose a ban"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_BAN_CLEAR"] = "Clear this ban"
-- Spoken when another player banned that civilization while this player was
-- choosing it; LekMod empties the slot instead and says nothing.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_BAN_TAKEN"] = "{1_Civ} was already banned"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_BANS_READY"] = "Bans ready"
-- A player may let the host choose their bans for them, and take that back.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_DELEGATE_BANS"] = "Let the host choose your bans"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RECLAIM_BANS"] = "Choose your own bans again"
-- Swapping whole drafts is mutual: each player asks against the other, and
-- the second ask completes it. The label says which way a pending ask points.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_REQUEST"] = "Ask to swap drafts"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_ACCEPT"] = "Accept the draft swap"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_CANCEL"] = "Withdraw your swap request"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_WANTED"] = "{1_Name} wants to swap drafts"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_DONE"] = "Swapped drafts with {1_Name}"
-- Against an AI or an empty Human Required seat there is nobody to answer, so
-- LekMod swaps at once.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_INSTANT"] = "Swap drafts with this seat now"
-- What the swap press did, since a request shows on screen only as a glow.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_REQUESTED"] = "Swap requested; waiting for {1_Name} to accept"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_SWAP_WITHDRAWN"] = "Swap request withdrawn"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_READY_ANNOUNCE"] = "{1_Name} readied bans"
-- A ban slot opens a chooser; the tooltip tells a first-time player what the
-- press does.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_BAN_SLOT_TT"] = "Opens the list of civilizations you can ban"
-- Remote changes LekMod shows only as redrawn icons. The rules line is
-- spoken to clients whenever the host's rules reach them (on joining, and on
-- every change); a change also clears everyone's ban readiness, which is
-- said only to a player who had readied.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULES_ANNOUNCE"] = "Draft rules: {1_Rules}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULES_BANS"] = {
    one = "{1_Count} ban per player",
    other = "{1_Count} bans per player",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULES_PICKS"] = {
    one = "{1_Count} pick per player",
    other = "{1_Count} picks per player",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULES_COASTALS"] = "{1_Count} guaranteed coastal"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULES_INLANDS"] = "{1_Count} guaranteed inland"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_READY_CLEARED"] = "Your bans are no longer ready"
-- Heard by the host when a player hands over their bans, or takes them back.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_HOST_GIVEN"] = "{1_Name} let you choose their bans"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_HOST_TAKEN_BACK"] = "{1_Name} took their bans back"
-- The hand just dealt, or the one a swap just delivered.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_HAND_DEALT"] = "Your draft: {1_Civs}"
-- Draft tab. The phase line leads the tab; the readiness list answers who the
-- lobby is waiting for.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_PHASE_BANNING"] =
    "Banning; the draft can be created once everyone is ready"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_PHASE_DEALT"] = "Drafts dealt; pick your civilization"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_PHASE_GAME_READY"] = "Draft locked while a player is ready to start"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_PHASE_HISTORY"] = "The draft can only be read in an ongoing game"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_READINESS"] = "Ban readiness"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_READINESS_ROW"] = "{1_Name}, {2_State}"
-- Draft rules, host-editable and readable by everyone. Coastal is LekMod's
-- own tag on a civilization, not a game mechanic, hence the explanations.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_BANS"] = "Bans per player"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_PICKS"] = "Picks per player"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_COASTALS"] = "Guaranteed coastal civilizations"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_COASTALS_TT"] = "How many coastal civilizations each player is dealt"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_INLANDS"] = "Guaranteed inland civilizations"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_INLANDS_TT"] =
    "How many civilizations each player is dealt that LekMod does not mark coastal"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_VANILLA"] = "Vanilla civilizations only"
-- NQ Tournament 11 is the name of a LekMod community tournament; keep it as is.
-- The list itself is read out by the next item.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_TOURNAMENT"] = "NQ Tournament 11 civilizations only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RULE_TOURNAMENT_TT"] =
    "Bans every civilization not on the NQ Tournament 11 list"
-- {1_Civs} is a comma-separated list of civilization names.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_TOURNAMENT_CIVS"] = "Tournament civilizations: {1_Civs}"
-- Host actions. Create deals every participant their civilizations; reset
-- goes back to the ban phase without discarding the bans already made;
-- restore deals the last draft again after a reset.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_CREATE"] = "Create draft"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_CREATE_TT"] = "Deal every player their civilizations"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RESET"] = "Reset draft"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RESET_TT"] = "Go back to the ban phase; bans are kept"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RESTORE"] = "Restore the previous draft"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_DRAFT_RESTORE_TT"] = "Deal the last draft again"
-- Lobby (PickerReader over the server listing). Row format reads as
-- "<server>, <members>, <map>" so the distinguishing server name comes
-- first; Members format speaks "X of Y" instead of the engine's "X/Y"
-- caption that screen readers mangle as "slash".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_SERVERS_TAB"] = "Servers"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_DETAILS_TAB"] = "Server details"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_NO_SERVERS"] = "No servers found."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_MEMBERS"] = "{1_Num} of {2_Max}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_PICKER_ROW"] = "{1_Server}, {2_Members}, {3_Map}"
-- Appended to a server row (and shown in its detail) when the host requires
-- DLC you do not have, so you hear the row is unjoinable before pressing Join.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_MISSING_DLC"] = "missing required DLC"
-- Spoken when a server-list refresh starts and when it finishes; the list
-- arrives over several seconds, so without these the user cannot tell whether
-- it is still loading or settled.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_REFRESHING"] = "Refreshing"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_REFRESH_DONE"] = "Refresh complete, {1_Count} games"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_SORT_ASC"] = "ascending"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_SORT_DESC"] = "descending"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOBBY_NO_SELECTION"] =
    "No server selected. Switch to the servers tab to pick one."
-- More front-end screen handler display names (continuation of the cluster
-- above; split only because LOAD-screen and choice-marker keys live between
-- the two sets). Each is spoken when the matching front-end Context opens.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_OPTIONS"] = "Options"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CREDITS"] = "Credits"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GAME_SETUP"] = "Set up game"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MAP_TYPE"] = "Map type"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MAP_SIZE"] = "Map size"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_DIFFICULTY"] = "Difficulty"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_GAME_SPEED"] = "Game speed"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CIVILIZATION"] = "Civilization"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SET_CIV_NAMES"] = "Name civilization"
-- Mod / scenario / DLC browser screens (continuation of the same cluster).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SCENARIOS"] = "Scenarios"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_CUSTOM_MOD_GAME"] = "Custom mod game"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_TUTORIAL"] = "Tutorial"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MODS_BROWSER"] = "Browse mods"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_PREMIUM_CONTENT"] = "DLC"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_WORLD_PICKER"] = "World size"
-- Appended to a tutorial entry when the mod-tracked completion flag for
-- that slot is set. LoadTutorial reads from g_TutorialEntries[i].
-- CompletedIcon:IsHidden().
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TUTORIAL_COMPLETED"] = "completed"
-- Prepended to a Choice item's label when its selectedFn returns truthy.
-- Used on browse-then-commit screens (ScenariosMenu, CustomMod,
-- LoadTutorial) so the user knows which row Start / Enter will launch.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOICE_SELECTED"] = "selected"
-- Compositional form: "selected, <label>" for Choice items that surface
-- the selection marker as a prefix on the entry's own text. Mirrors the
-- InGame copy because BaseMenuItems is shared between Contexts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHOICE_SELECTED_NAMED"] = "selected, {1_Label}"
-- Civ-picker entry prefixes: colons are read by screen readers as a brief
-- pause, so "Unique ability: Glory of Rome, +25% Wonder production" parses
-- as prefix then value without needing extra connective words.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIQUE_ABILITY"] = "Unique ability"
-- Compositional form: "<name>, unique ability" for the load screen's
-- civ-trait row, where the trait name leads and the role label tails.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIQUE_ABILITY_NAMED"] = "{1_Name}, unique ability"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIQUE_UNIT"] = "Unique unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIQUE_BUILDING"] = "Unique building"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNIQUE_IMPROVEMENT"] = "Unique improvement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LOADING"] = "Loading game"
-- Map-generation progress (CivVAccess_MapGenProgress), spoken from inside
-- LekMod's Lekmap Pangaea map script while it regenerates the map until
-- one passes its spawn checks. Nothing is spoken for a map accepted on the
-- first pass. "Lekmap" is the map script's proper name; keep it as is.
-- {1_Cap} is the script's own regeneration limit (300).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAPGEN_REGENERATING"] =
    "Lekmap rejected the map and is generating another. It keeps going until a map passes its spawn checks, up to {1_Cap} tries, which can take several minutes."
-- Periodic tick, every ten seconds or so. {1_Attempt} is the pass number,
-- {2_Seconds} the whole seconds spent so far (also the plural count).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAPGEN_ATTEMPT"] = {
    one = "Map attempt {1_Attempt}, {2_Seconds} second.",
    other = "Map attempt {1_Attempt}, {2_Seconds} seconds.",
}
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAPGEN_ACCEPTED"] = {
    one = "Map accepted on attempt {1_Attempt} after {2_Seconds} second. Loading continues.",
    other = "Map accepted on attempt {1_Attempt} after {2_Seconds} seconds. Loading continues.",
}
-- The script hit its limit and kept the last map it made; that map failed
-- the spawn checks, so the starts may be uneven.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAPGEN_GAVE_UP"] = {
    one = "Lekmap gave up after {1_Attempt} maps in {2_Seconds} second and kept the last one. Starts may be uneven. Loading continues.",
    other = "Lekmap gave up after {1_Attempt} maps in {2_Seconds} seconds and kept the last one. Starts may be uneven. Loading continues.",
}
-- Appended to the load-screen unique-unit / unique-building label so the
-- user hears what the unique stands in for ("Jaguar, unique unit, replaces
-- Warrior"). Matches the Replaces: row sighted players see on hover after
-- loading completes.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLACES"] = "replaces {1_Name}"
-- Generic "<label>, <state>" template used by VirtualToggle items in
-- BaseMenuItems. Mirrors the InGame copy because BaseMenuItems is
-- shared between Contexts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABEL_STATE"] = "{1_Label}, {2_State}"
-- Generic "<label> <value>" template for label-and-bare-number lines
-- (POP_SCORE / DEMOGRAPHICS_RANK on Hall of Fame and Leaderboard rows,
-- both loaded as front-end child Contexts of OtherMenu). Mirrors the
-- InGame copy.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABEL_VALUE"] = "{1_Label} {2_Value}"
-- Generic "<label> <list>" template used by the mods-in-use preamble
-- (and by ReligionOverview in-game). Same key in both Contexts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LABELED_LIST"] = "{1_Label} {2_List}"
-- Generic widget state words. Spoken by BaseMenuItems Checkbox / Textfield
-- and by VirtualToggle items as the trailing token after the control's own
-- label (e.g. "Quick Movement, on" / "Game name, edit"). Distinct keys so
-- locales can use different particles for boolean state vs editing state.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHECK_ON"] = "on"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CHECK_OFF"] = "off"
-- Static suffix announcing a Textfield item is editable; spoken on focus.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_EDIT"] = "edit"
-- Spoken when the field is empty (no value to read out).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_BLANK"] = "blank"
-- Spoken on Enter when the user opens the in-place editor for the field.
-- {1_Label} is the field's normal label.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_EDITING"] = "editing {1_Label}"
-- Spoken on Escape when a mid-edit value is reverted to its prior value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_TEXTFIELD_RESTORED"] = "{1_Label} restored"
-- Verbosity-gated control-type tags. Spoken at the END of an item's
-- announcement when the Verbosity setting is on, so the leading
-- distinguishing word is unaffected. Kind names follow screen-reader
-- convention rather than the BaseMenuItems internal `kind` field
-- (pulldown announces as "combo box"; group announces as "submenu";
-- checkbox announces as "toggle").
-- Choice and Text items intentionally have no tag. Textfield speaks
-- TEXTFIELD_EDIT inline in its announce and has no entry here. Mirrored
-- from the InGame copy because BaseMenuItems is shared between Contexts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_BUTTON"] = "button"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_CHECKBOX"] = "toggle"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_SLIDER"] = "slider"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_PULLDOWN"] = "combo box"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_KIND_GROUP"] = "submenu"
-- Verbosity-gated position template appended after a BaseMenu item's
-- full announcement. {1_Num} is the cursor's 1-based rank among
-- navigable siblings; {2_Num} is the count of navigable siblings.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_VERBOSE_POSITION"] = "{1_Num} of {2_Num}"
-- Disambiguating labels: the game's UI reuses a single label for two visually-
-- separated controls (grid header or fullscreen/windowed toggle distinguishes
-- sighted users). Without that visual context the two items announce
-- identically, so the mod relabels the second half of each pair.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_OPSCREEN_SMTP_FROM_EMAIL"] = "Sender email address"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_OPSCREEN_RESOLUTION_FS"] = "Fullscreen resolution"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_OPSCREEN_RESOLUTION_W"] = "Windowed resolution"
-- Checkbox-gated numeric fields: the checkbox labels the feature, the edit
-- field sets the count. Distinct labels so back-to-back announcements
-- ("Max Turns, on" -> "Max Turns, edit, 500") do not start with the same word.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FIELD_MAX_TURNS"] = "Turn count"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FIELD_TURN_TIMER"] = "Timer seconds"
-- Options-screen countdown popup. Shown 20s after resolution / language
-- change; auto-reverts if the user takes no action.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_OPTIONS_COUNTDOWN_INTRO"] = "{1_Message}. Reverting in 20 seconds."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_OPTIONS_COUNTDOWN_EXPIRED"] = "Time expired, reverted."
-- Spoken when the engine's Reconnect overlay (CONNECTION_STATUS_RECONNECTING)
-- becomes visible after a multiplayer link drop. Stays on screen until the
-- session resumes or aborts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MP_RECONNECTING"] = "Reconnecting"
-- Advanced Setup + MP Setup (nested menus).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_ADVANCED_SETUP"] = "Advanced setup"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_MP_GAME_SETUP"] = "Multiplayer game setup"
-- {1} 1-based slot number, {2} civ description from the slot's pulldown,
-- {3} team text from the slot's team pulldown (already includes "Team N").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_AI_SLOT"] = "AI {1_Num}, {2_Civ}, {3_Team}"
-- Human slot label: {1} civ text (from CivPulldown button or, when custom
-- name is set, from CivName), {2} team text.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HUMAN_SLOT"] = "You, {1_Civ}, {2_Team}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GROUP_PLAYERS"] = "Players"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GROUP_AI_PLAYERS"] = "AI players"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GROUP_VICTORY_CONDITIONS"] = "Victory conditions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GROUP_GAME_OPTIONS"] = "Game options"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_GROUP_DLC_ALLOWED"] = "DLC allowed"
-- Preamble for Advanced Setup when random world size is on. Engine hides
-- every slot Root in that state, so the Players group collapses and Add
-- AI is disabled. Tell the user why and point at the remedy.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_UNKNOWN_PLAYERS_STATUS"] =
    "AI players cannot be customized while random map size is selected. Pick a specific map size to edit the player list."
-- Textfield label for the multiplayer game-name input. The engine's TextEntry
-- has no visible label (the field sits beneath an unrelated header), so the
-- accessibility layer supplies its own.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_FIELD_GAME_NAME"] = "Game name"
-- Map-type entry suffix announced after the map's name/description when
-- the map's Map_Sizes rows constrain the available world sizes. {1} is a
-- single size label or a comma-separated list.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SIZE_ONLY"] = "{1_Size} only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MAP_SIZE_LIMITED"] = "sizes: {1_Sizes}"
-- Type-ahead search feedback. NO_MATCH is spoken when a buffer narrows to
-- zero results; CLEARED fires on backspace-to-empty or Esc while search is
-- active. Buffer is echoed raw so the user can hear what they typed.
-- Mirrored in the InGame strings file because TypeAheadSearch runs from
-- both front-end and in-game BaseMenu Contexts.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SEARCH_NO_MATCH"] = "no match for {1_Buffer}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SEARCH_CLEARED"] = "search cleared"
-- Help overlay (Shift+?). keyLabels use "or" (not slash) so screen readers
-- speak them cleanly; descriptions stay purpose-centric ("Navigate items"
-- not "Previous item" / "Next item"). Pairs must match across handlers or
-- the keyLabel dedupe in HandlerStack.collectHelpEntries won't collapse
-- equivalent entries. Mirrored in the InGame strings file because the
-- help overlay is reachable from every Context that routes through
-- InputRouter.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_HELP"] = "Help"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_ENTRY"] = "{1_Key}, {2_Description}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_AZ09"] = "Letters"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_UP_DOWN"] = "Up or down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_HOME_END"] = "Home or end"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ENTER_SPACE"] = "Enter or space"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_LEFT_RIGHT"] = "Left or right"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_LEFT_RIGHT"] = "Shift plus left or right"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_UP_DOWN"] = "Control plus up or down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_UP_DOWN"] = "Alt plus up or down"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ALT_HOME_END"] = "Alt plus home or end"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_TAB"] = "Tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_TAB"] = "Shift plus tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F1"] = "F1"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_BACKSLASH"] = "Backslash"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ESC"] = "Escape"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_ENTER"] = "Enter"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_QUESTION"] = "Question mark"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_SEARCH"] = "Type to search"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NAV_ITEMS"] = "Navigate items"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_FIRST_LAST"] = "Jump to first or last"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ACTIVATE"] = "Activate"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST"] = "Adjust value or drill in"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST_BIG"] = "Adjust value in larger steps"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_GROUP"] = "Jump to previous or next group"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_SECTIONS"] = "Review the current item in sections"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_FIRST_LAST"] = "First or last section"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_NEXT_TAB"] = "Next tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_PREV_TAB"] = "Previous tab"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_READ_HEADER"] = "Read screen header"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL"] = "Cancel"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_I"] = "Control plus I"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CIVILOPEDIA"] = "Open Civilopedia entry for the current item"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE"] = "Close"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL_EDIT"] = "Cancel edit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_COMMIT_EDIT"] = "Commit edit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_F12"] = "F12"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_SHIFT_F12"] = "Control plus Shift plus F12"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_OPEN_SETTINGS"] = "Open settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE_SETTINGS"] = "Close settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_DESC_TOGGLE_MUTE"] = "Pause or resume mod"
-- More Help group: always-present links at the bottom of the help overlay
-- that open external pages in the system browser via the proxy's browser
-- binding.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_GROUP_MORE"] = "More help"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_OPEN_README"] = "Open mod read me"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_HELP_OPEN_DISCORD"] = "Join mod Discord server"
-- Settings overlay strings. Reachable from every Context that routes
-- through InputRouter, so duplicated in the InGame copy as well.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_SETTINGS"] = "Settings"
-- Top-level drillable labels. The Settings menu groups individual prefs
-- into five buckets so the list isn't a flat wall of toggles.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_GENERAL"] = "General settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_CURSOR"] = "Cursor settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_AUDIO"] = "Audio settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_SCANNER"] = "Scanner settings"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_GROUP_NOTIFICATIONS"] = "Notifications"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_CUE_MODE"] = "Terrain audio earcons"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_SPEECH_ONLY"] = "Speech only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_SPEECH_PLUS_CUES"] = "Speech and audio cues"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_VERBOSE_UI"] = "Verbose UI"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEEP_FOCUS"] = "Keep game running in background"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MAP_HIGHLIGHT"] = "Highlight cursor and scanner on screen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_DIRECTION_LONG_FORM"] = "Long compass directions"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_LAYOUT"] = "Keyboard layout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_AUTO"] = "Automatic"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_QWERTY"] = "QWERTY"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_AZERTY"] = "AZERTY"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_QWERTZ"] = "QWERTZ"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_KEYBOARD_ITALIAN"] = "Italian"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AUDIO_CUES_ONLY"] = "Audio cues only"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_MASTER_VOLUME"] = "Terrain earcon volume"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_VOLUME_VALUE"] = "Terrain earcon volume, {1_Num} percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_VOLUME"] = "Beacon volume"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_VOLUME_VALUE"] = "Beacon volume, {1_Num} percent"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_RANGE"] = "Beacon audible distance"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BEACON_RANGE_VALUE"] = "Beacon audible distance, {1_Num} hexes"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_AUTO_MOVE"] = "Scanner auto-move cursor"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_FOLLOWS_SELECTION"] = "Cursor follows selected unit"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_MODE"] = "Cursor coordinates while moving"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_OFF"] = "Off"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_PREPEND"] = "Speak before move announcement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_COORD_APPEND"] = "Speak after move announcement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_BORDER_ALWAYS_ANNOUNCE"] = "Always announce territory in tile readout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_ENEMY_ADJACENT_WARN"] = "Warn when adjacent to enemy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_COORDS"] = "Scanner shows coordinates"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_COMPASS_DIRECTION"] = "Scanner uses compass direction"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_GROUP_CITIES"] = "Scanner groups cities by civilization"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_GROUP_NAMED_UNITS"] =
    "Scanner groups named units with their type"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_DIRECTION_BEEP"] = "Scanner plays directional beep"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_WAYPOINTS_SELECTED_ONLY"] =
    "Show only selected unit waypoints in scanner"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_SCANNER_DIRECTION_SCOPE"] = "Scanner can limit entries to one direction"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_CURSOR_WAYPOINTS_SELECTED_ONLY"] =
    "Show only selected unit waypoints in tile readout"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_READ_SUBTITLES"] = "Read subtitles"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_REVEAL_ANNOUNCE"] = "Announce visibility changes while moving"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_AI_COMBAT_ANNOUNCE"] = "Announce AI combat resolution"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_FOREIGN_UNIT_WATCH_ANNOUNCE"] =
    "Announce visibility changes at turn start"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_FOREIGN_CLEAR_ANNOUNCE"] =
    "Announce camps and ruins others claimed in view"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_TURN_START_SOUND"] = "Play turn-start sound in single player"
-- Per-owner unit-movement announcement toggles, under one drillable. Each
-- gates speech for its owner bucket only, split military / civilian; the
-- F7 Unit Moves log populates regardless.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES"] = "Announce unit movements"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_OWN_MILITARY"] = "Your queued military moves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_OWN_CIVILIAN"] = "Your queued civilian moves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_HOSTILE_MILITARY"] = "Hostile military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_HOSTILE_CIVILIAN"] = "Hostile civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_NEUTRAL_MILITARY"] = "Neutral military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_NEUTRAL_CIVILIAN"] = "Neutral civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_CITY_STATE_MILITARY"] = "City-State military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_CITY_STATE_CIVILIAN"] = "City-State civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_BARBARIAN_MILITARY"] = "Barbarian military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_BARBARIAN_CIVILIAN"] = "Barbarian-held civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_TEAMMATE_MILITARY"] = "Teammate military units"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_UNIT_MOVES_TEAMMATE_CIVILIAN"] = "Teammate civilians"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET"] = "Reset all settings to defaults"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET_CONFIRM"] = "Reset all settings to defaults?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SETTINGS_RESET_DONE"] = "Settings reset."
-- LoadMenu (PickerReader over the save picker). Saves-tab label, details-tab
-- label, empty-list placeholder, delete confirmation (format key takes the
-- save's display name), post-delete acknowledgement. The two PICKER_READER_
-- keys are duplicated from InGame/CivVAccess_InGameStrings_en_US.lua so the
-- Shared PickerReader resolves them from the front-end sandbox too (each
-- Context has its own CivVAccess_Strings table).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOAD_SORT_BY"] = "Sort by"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOAD_SAVES_TAB"] = "Saves"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOAD_DETAILS_TAB"] = "Save details"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOAD_NO_SAVES"] = "No saves in this list."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOAD_DELETE_CONFIRM"] = "Delete {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOAD_DELETED"] = "Save deleted."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_LOAD_MOD_VERSION"] = "{1_Name} version {2_Version}"
-- LoadReplayMenu (PickerReader over the replay picker). Engine's
-- TXT_KEY_NO_REPLAYS serves as the empty-list placeholder; delete confirm
-- reuses TXT_KEY_CIVVACCESS_LOAD_DELETE_CONFIRM. Replay-specific tab names
-- and post-delete acknowledgement below.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_LOAD_REPLAY"] = "Load replay"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_LIST_TAB"] = "Replays"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_DETAILS_TAB"] = "Replay details"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_DELETED"] = "Replay deleted."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_NO_SELECTION"] =
    "No replay selected. Switch to the replays tab to pick one."
-- ReplayViewer (the per-turn event log viewer that opens after picking a
-- replay file). Same {Turn, Text} message shape end-game uses, populated
-- from g_ReplayInfo.Messages here. Panel label is the screen-reader name
-- of the engine's ReplayInfoPulldown (Messages / Graphs / Map selector).
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_REPLAY_VIEWER"] = "Replay"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_PANEL_LABEL"] = "panel"
-- Drillable label for a per-turn group of replay messages. Children inside
-- the group drop the turn prefix since the group label provides it.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_REPLAY_TURN_GROUP"] = "Turn {1_Turn}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PICKER_READER_EMPTY"] = "No content for this entry."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_PICKER_READER_NO_SELECTION"] =
    "No entry selected. Switch to the {1_TabName} tab to pick one."
-- InstalledPanel (PickerReader over the installed mods list, child of
-- ModsBrowser). Picker-row label templates carry the mod name then state;
-- confirmation formats take the display name and embed it in a question.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_SCREEN_INSTALLED_PANEL"] = "Installed mods"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_LIST_TAB"] = "Mods"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_DETAILS_TAB"] = "Details"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_NO_MODS"] = "No mods installed."
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_SORT_BY"] = "Sort by"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_APPLY_OPTIONS"] = "Apply"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_STATE"] = "State"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_STATE_ENABLED"] = "enabled"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_STATE_DISABLED"] = "disabled"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_ENABLE_BLOCKED"] = "Cannot enable: {1_Reason}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_PICKER_ROW"] = "{1_Name}, {2_State}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_PICKER_NEEDS_UPDATE"] = "{1_Name}, {2_State}, needs update"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_VERSION_RANGE"] = "{1_Name} version {2_MinVersion} to {3_MaxVersion}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_VERSION_SUFFIX"] = "{1_Name} version {2_Version}"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_DISABLE_CONFIRM"] = "Disable {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_DELETE_CONFIRM"] = "Delete {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_UNSUBSCRIBE_CONFIRM"] = "Unsubscribe from {1_Name}?"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_DELETE_WITH_USER_DATA"] = "Delete with user data"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_MODS_DELETED"] = "Mod removed."
-- Spoken replacements for [ICON_*] markup. Registered into TextFilter by
-- CivVAccess_Icons.lua; the filter substitutes the bracket token inline
-- with the spoken text. Duplicated into the in-game strings file because
-- each Context has its own CivVAccess_Strings table (per-Context sandbox).
-- Keep the two in sync when adding / renaming icon keys.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLD"] = "gold"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_FOOD"] = "food"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_PRODUCTION"] = "production"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CULTURE"] = "culture"
-- Dedup-only alias. Engine source: TXT_KEY_TECH_RADIO_HELP ("greatly
-- increases the [ICON_CULTURE] Cultural output of a city"). Pedia prose
-- pairs [ICON_CULTURE] with the adjective "Cultural", which the "culture"
-- primary does not collapse against. Match the adjective form.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CULTURE_ALT"] = "cultural"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_SCIENCE"] = "science"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RESEARCH"] = "science"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_FAITH"] = "faith"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_TOURISM"] = "tourism"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_INFLUENCE"] = "influence"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE"] = "great people"
-- Dedup-only alias. Engine source: the singular pairings in base text such
-- as TXT_KEY_RELIGION_GREAT_PERSON_FOCUS ("Great Person Focus") and "a
-- Great Person of your choice" boilerplate. See the "_ALT keys" note in
-- the orientation block for translator guidance.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT"] = "great person"
-- Per-specialist title aliases. Engine source: TXT_KEY_SPECIALIST_<X>_TITLE
-- in CIV5GameTextInfos_Objects.xml. en_US prints "Great <X> Points:";
-- locales whose phrasings share no common prefix (e.g. fr_FR "Points
-- d'artistes illustres :", "Points de savants illustres :") need one
-- entry per specialist. Match the literal engine phrase in the target
-- locale; do NOT translate the en_US value.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_ARTIST"] = "great artist points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_ENGINEER"] = "great engineer points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_MERCHANT"] = "great merchant points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_SCIENTIST"] = "great scientist points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_PEOPLE_ALT_GPP"] = "gpp"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_WORK"] = "great work"
-- Vox Populi countable yields the engine help builder renders bare
-- ("+N[icon]"); the primary speaks the full label when standalone, the
-- _ALT collapses against the shorter written pairing in prose.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_BORDER_GROWTH"] = "border growth points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_BORDER_GROWTH_ALT"] = "border growth"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLDEN_AGE"] = "golden age points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GOLDEN_AGE_ALT"] = "golden age"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_GENERAL"] = "great general points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_GENERAL_ALT"] = "great general"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_ADMIRAL"] = "great admiral points"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_GREAT_ADMIRAL_ALT"] = "great admiral"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_POPULATION"] = "population"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_POPULATION_ALT"] = "citizen"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_STRENGTH"] = "combat strength"
-- Dedup-only alias. Engine source: TXT_KEY_PRODUCTION_STRENGTH (en_US
-- "[ICON_STRENGTH] Strength: N", fr_FR "[ICON_STRENGTH] Puissance : N").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_STRENGTH_ALT"] = "strength"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH"] = "ranged combat strength"
-- Dedup-only alias. Engine source: TXT_KEY_PRODUCTION_RANGED_STRENGTH.
-- Some locales' emissions already match the icon's primary spoken form
-- word-for-word (fr_FR "Puissance de combat à distance"); the alias is
-- dormant there and "" is fine.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT"] = "ranged strength"
-- [ICON_RANGE_STRENGTH] also illustrates related labels in ability prose
-- that "ranged combat strength" / "ranged strength" do not collapse:
-- "Ranged Strike", "Ranged Attack", "Range", "City Strike Strength".
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_STRIKE"] = "ranged strike"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_ATTACK"] = "ranged attack"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_RANGE"] = "range"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_RANGE_STRENGTH_ALT_CITY_STRIKE"] = "city strike strength"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_MOVEMENT"] = "moves"
-- Dedup-only alias. Engine source: TXT_KEY_TRAIT_VIKING_FURY (Denmark's
-- Viking Fury, "+1 Movement [ICON_MOVES]"). Base text pairs [ICON_MOVES]
-- with the noun "Movement", which the "moves" primary does not collapse
-- against. Match the noun form.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_MOVEMENT_ALT"] = "movement"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_HAPPY"] = "happiness"
-- Dedup-only alias. Base text pairs the positive-happy glyph with "Happy"
-- as well as "Happiness"; match the shorter form in the target locale.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_HAPPY_ALT"] = "happy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_UNHAPPY"] = "unhappiness"
-- Dedup-only alias. Base text pairs the unhappy glyph with "unhappy"
-- alongside "unhappiness"; match the shorter form.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_UNHAPPY_ALT"] = "unhappy"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_ARROW_LEFT"] = "left"
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_ARROW_RIGHT"] = "right"
-- Checkmark marking a met condition in a requirement list (the
-- pledge-to-protect tooltip). Reads as a noun in the instruction ("must
-- have a checkmark next to it") and as a met-marker on a condition line
-- ("checkmark Allied with City-State").
CivVAccess_Strings["TXT_KEY_CIVVACCESS_ICON_CHECKMARK"] = "checkmark"

-- Spoken when Esc backs out of a yes / no confirm (deleting or overwriting
-- a save) without acting.
CivVAccess_Strings["TXT_KEY_CIVVACCESS_CANCELED"] = "canceled"

-- Apply the active locale's overlay so every Context that includes this
-- baseline gets the localized overrides. Without this, secondary front-end
-- Contexts (each runs in its own env with its own CivVAccess_Strings) would
-- only see the en_US table and speak mod-authored strings in English
-- regardless of locale.
include("CivVAccess_StringsLoader")
StringsLoader.loadOverlay("CivVAccess_FrontEndStrings")
