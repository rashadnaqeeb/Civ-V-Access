"""Client for the Civ V Access dev server (docs/llm-docs/dev-server.md).

Stdlib only. Talks to the debug HTTP listener the proxy opens on
127.0.0.1:8774 when the dev server is enabled (tools/devserver/enable.ps1).
Every command prints the server's plain-text reply.

    py tools/devserver/civdev.py health
    py tools/devserver/civdev.py state
    py tools/devserver/civdev.py keys
    py tools/devserver/civdev.py eval "Game.GetGameTurn()" [--context top]
    py tools/devserver/civdev.py eval -f snippet.lua
    py tools/devserver/civdev.py input Ctrl+Shift+S Down*3 Enter [--via router]
    py tools/devserver/civdev.py type "Rome"
    py tools/devserver/civdev.py wait "Game.GetGameTurn() > 10" [--timeout 60000]
    py tools/devserver/civdev.py wait --speech "Your turn"
    py tools/devserver/civdev.py speech [--since N] [--wait MS] [--detail]
    py tools/devserver/civdev.py log [--since N] [--grep TEXT]
    py tools/devserver/civdev.py lualog [--lines 100] [--grep TEXT]
    py tools/devserver/civdev.py mute [on|off]
    py tools/devserver/civdev.py gamewait health|menu|ingame [--timeout 240]
    py tools/devserver/civdev.py quit [--force]

Port: --port, else CIVVACCESS_DEV_PORT, else 8774.
Exit codes: 0 ok, 1 HTTP error status or wait not satisfied, 2 server not
reachable (or, for gamewait, the game process is gone).
"""

import argparse
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

DEFAULT_PORT = 8774
GAME_EXES = ("CivilizationV.exe", "CivilizationV_DX11.exe", "CivilizationV_Tablet.exe")


class Unreachable(Exception):
    pass


def base_url(port):
    return "http://127.0.0.1:%d" % port


def call(port, route, params=None, body=None, timeout=150):
    """Returns (status, text). Raises Unreachable when nothing listens."""
    url = base_url(port) + "/" + route
    if params:
        clean = {k: v for k, v in params.items() if v is not None}
        if clean:
            url += "?" + urllib.parse.urlencode(clean, quote_via=urllib.parse.quote)
    data = body.encode("utf-8") if body is not None else None
    req = urllib.request.Request(url, data=data, method="POST" if data is not None else "GET")
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, resp.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")
    except (urllib.error.URLError, ConnectionError, TimeoutError, OSError) as e:
        raise Unreachable(str(e))


def game_running():
    """True while any Civ V executable is in the process list."""
    try:
        out = subprocess.run(
            ["tasklist", "/FO", "CSV", "/NH"], capture_output=True, text=True, timeout=15
        ).stdout
    except (OSError, subprocess.SubprocessError):
        return True  # can't tell; don't report the game as gone
    return any(('"%s"' % exe).lower() in out.lower() for exe in GAME_EXES)


def emit(status, text):
    sys.stdout.write(text if text.endswith("\n") or not text else text + "\n")
    return 0 if status == 200 else 1


def cmd_gamewait(args):
    """Poll until the game reaches a state: health (server up), menu (front
    end with a mod menu on the stack), ingame (the in-game boot has seated
    Baseline, i.e. LoadScreenClose has run)."""
    deadline = time.monotonic() + args.timeout
    # "Gone" only counts once a Civ process has been seen: a Steam launch can
    # spend a while (DRM relaunch, a first-run install script behind UAC)
    # with no game process at all, and that is not the game dying.
    seen = False
    gone_since = None
    while time.monotonic() < deadline:
        try:
            if args.target == "health":
                status, text = call(args.port, "health", timeout=5)
                if status == 200:
                    print(text, end="")
                    return 0
            else:
                status, text = call(args.port, "state", timeout=10)
                if status == 200:
                    lines = text.splitlines()
                    in_game = "context: in game" in lines
                    seated = any(l.strip().lstrip("> ").startswith("Baseline") for l in lines)
                    if args.target == "ingame" and in_game and seated:
                        print(text, end="")
                        return 0
                    if args.target == "menu" and not in_game and "> " in text:
                        print(text, end="")
                        return 0
            gone_since = None
        except Unreachable:
            if game_running():
                seen = True
                gone_since = None
            elif seen:
                gone_since = gone_since or time.monotonic()
                if time.monotonic() - gone_since > 30:
                    print("game process is gone")
                    return 2
        time.sleep(0.5)
    print("timed out waiting for %s" % args.target)
    return 1


def cmd_quit(args):
    if args.force:
        try:
            return emit(*call(args.port, "quit", {"force": "1"}, body="", timeout=10))
        except Unreachable:
            print("server not reachable (already gone?)")
            return 0
    try:
        status, text = call(args.port, "quit", body="", timeout=30)
        print(text, end="")
    except Unreachable:
        print("server not reachable (already gone?)")
        return 0
    deadline = time.monotonic() + args.timeout
    while time.monotonic() < deadline:
        try:
            call(args.port, "health", timeout=3)
        except Unreachable:
            print("game exited")
            return 0
        time.sleep(0.5)
    print("still up after %ds; forcing" % args.timeout)
    try:
        return emit(*call(args.port, "quit", {"force": "1"}, body="", timeout=10))
    except Unreachable:
        return 0


def main():
    # The server sends UTF-8 (game text has symbols such as the copyright
    # sign); the Windows console default code page would mangle it.
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description="Civ V Access dev server client")
    ap.add_argument("--port", type=int, default=int(os.environ.get("CIVVACCESS_DEV_PORT", DEFAULT_PORT)))
    sub = ap.add_subparsers(dest="cmd", required=True)

    sub.add_parser("health")
    sub.add_parser("state")
    sub.add_parser("keys")

    p = sub.add_parser("eval")
    p.add_argument("code", nargs="?")
    p.add_argument("-f", "--file")
    p.add_argument("--context")
    p.add_argument("--depth", type=int)
    p.add_argument("--settle", type=int)

    p = sub.add_parser("input")
    p.add_argument("chords", nargs="+")
    p.add_argument("--via", choices=("window", "router"))
    p.add_argument("--settle", type=int)

    p = sub.add_parser("type")
    p.add_argument("text")
    p.add_argument("--settle", type=int)

    p = sub.add_parser("wait")
    p.add_argument("expr", nargs="?")
    p.add_argument("--speech")
    p.add_argument("--timeout", type=int, default=10000, help="milliseconds")
    p.add_argument("--interval", type=int, help="ms between checks (default 100)")
    p.add_argument("--context")

    for name in ("speech", "log"):
        p = sub.add_parser(name)
        p.add_argument("--since", type=int, default=0)
        p.add_argument("--wait", type=int, help="block up to MS for a new line")
        p.add_argument("--grep")
        if name == "speech":
            p.add_argument("--detail", action="store_true")

    p = sub.add_parser("lualog")
    p.add_argument("--lines", type=int, default=100)
    p.add_argument("--grep")

    p = sub.add_parser("mute")
    p.add_argument("state", nargs="?", choices=("on", "off"))

    p = sub.add_parser("gamewait")
    p.add_argument("target", choices=("health", "menu", "ingame"))
    p.add_argument("--timeout", type=float, default=240, help="seconds")

    p = sub.add_parser("quit")
    p.add_argument("--force", action="store_true")
    p.add_argument("--timeout", type=float, default=30, help="seconds before forcing")

    args = ap.parse_args()
    try:
        if args.cmd in ("health", "state", "keys"):
            return emit(*call(args.port, args.cmd))
        if args.cmd == "eval":
            code = open(args.file, encoding="utf-8").read() if args.file else args.code
            if not code:
                ap.error("eval needs code or -f FILE")
            params = {"context": args.context, "depth": args.depth, "settle": args.settle}
            return emit(*call(args.port, "eval", params, body=code))
        if args.cmd == "input":
            params = {"via": args.via, "settle": args.settle}
            return emit(*call(args.port, "input", params, body=" ".join(args.chords)))
        if args.cmd == "type":
            return emit(*call(args.port, "type", {"settle": args.settle}, body=args.text))
        if args.cmd == "wait":
            params = {
                "timeout": args.timeout,
                "interval": args.interval,
                "context": args.context,
                "speech": args.speech,
            }
            status, text = call(
                args.port, "wait", params, body=args.expr or "", timeout=args.timeout / 1000 + 30
            )
            emit(status, text)
            return 0 if status == 200 and "satisfied: yes" in text else 1
        if args.cmd in ("speech", "log"):
            params = {"since": args.since, "wait": args.wait, "grep": args.grep}
            if args.cmd == "speech" and args.detail:
                params["detail"] = 1
            return emit(*call(args.port, args.cmd, params))
        if args.cmd == "lualog":
            return emit(*call(args.port, "lualog", {"lines": args.lines, "grep": args.grep}))
        if args.cmd == "mute":
            return emit(*call(args.port, "mute", {"on": {"on": "1", "off": "0"}.get(args.state)}))
        if args.cmd == "gamewait":
            return cmd_gamewait(args)
        if args.cmd == "quit":
            return cmd_quit(args)
    except Unreachable as e:
        print("dev server not reachable on port %d: %s" % (args.port, e))
        return 2
    return 1


if __name__ == "__main__":
    sys.exit(main())
