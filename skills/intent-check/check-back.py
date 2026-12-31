#!/usr/bin/env python3
"""Find the terminal that wrote a plan, so the builder can send its report back.

Used by check-back.md (the ending shared by /quick, /cascade, /cascade-light and
/waterfall). It never sends a message and never starts Claude; it only looks.

  check-back.py stamp PLAN           record THIS terminal in PLAN as its planning terminal
  check-back.py find PLAN            say which conversation wrote PLAN, and whether it is open
  check-back.py find-builder PLAN    say which conversation BUILT PLAN, and whether it is open
  check-back.py wait FILE MINUTES    return when FILE exists and has stopped changing

Why a conversation ID and not a name (2026-12-26): three open terminals were all
called "kindra-c6". The ID is unique, and it still works after the terminal closes.
"""
import datetime
import glob
import json
import os
import re
import subprocess
import sys
import time

CLAUDE = os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude")
HEADING = "## Planning Terminal"
UUID = r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"


def really_running(rec):
    """The pid is alive AND is the same process, not a new one that reused the number."""
    env = dict(os.environ, TZ="UTC", LC_ALL="C")
    out = subprocess.run(["ps", "-o", "lstart=", "-p", str(rec.get("pid"))],
                         capture_output=True, text=True, env=env).stdout
    if not out.strip():
        return False
    return "procStart" not in rec or out.split() == rec["procStart"].split()


def open_terminals():
    found = []
    for path in glob.glob(os.path.join(CLAUDE, "sessions", "*.json")):
        try:
            with open(path) as f:
                rec = json.load(f)
        except (OSError, ValueError):
            continue
        if rec.get("sessionId") and really_running(rec):
            found.append(rec)
    return found


def transcript(session_id):
    hits = glob.glob(os.path.join(CLAUDE, "projects", "*", session_id + ".jsonl"))
    return hits[0] if hits else None


def folder_of(path):
    """The folder the conversation was started in; resuming only works from there."""
    with open(path, errors="replace") as f:
        for line in f:
            try:
                cwd = json.loads(line).get("cwd")
            except ValueError:
                continue
            if cwd:
                return cwd
    return None


def earliest_mention(plan):
    """For a plan with no record: the conversation that mentioned its file name first."""
    name = os.path.basename(plan)
    files = glob.glob(os.path.join(CLAUDE, "projects", "*", "*.jsonl"))
    mine = os.environ.get("CLAUDE_CODE_SESSION_ID", "")
    best = None
    for path in files:
        sid = os.path.basename(path)[:-6]
        if sid == mine or not re.fullmatch(UUID, sid):
            continue
        with open(path, errors="replace") as f:
            for line in f:
                if name in line:
                    m = re.search(r'"timestamp":"([^"]+)"', line)
                    if m and (best is None or m.group(1) < best[0]):
                        best = (m.group(1), sid)
                    if m:
                        break
    return best[1] if best else None


def builder_of(plan):
    """The conversation that saved the plan's final report; else the last one where a
    person typed a build line naming the plan. The report comes first because the same
    line is sometimes typed in two terminals and only one of them does the work."""
    stem = re.sub(r"\.md$", "", os.path.basename(plan))
    typed = re.compile(r"<command-name>/(quick|cascade|cascade-light|waterfall)</command-name>")
    saved, started = None, None
    for path in glob.glob(os.path.join(CLAUDE, "projects", "*", "*.jsonl")):
        sid = os.path.basename(path)[:-6]
        if not re.fullmatch(UUID, sid):
            continue
        with open(path, errors="replace") as f:
            for line in f:
                if stem not in line:
                    continue
                try:
                    rec = json.loads(line)
                except ValueError:
                    continue
                msg = rec.get("message")
                content = msg.get("content") if isinstance(msg, dict) else None
                when = rec.get("timestamp") or ""
                # A typed command is plain text; a tool result quoting one is a list.
                if rec.get("type") == "user" and isinstance(content, str) \
                        and content.startswith("<command-") and typed.search(content):
                    started = max(started or ("", ""), (when, sid))
                if rec.get("type") == "assistant" and isinstance(content, list):
                    for part in content:
                        if part.get("type") == "tool_use" and part.get("name") == "Write" \
                                and os.path.basename(part["input"].get("file_path", "")) \
                                == stem + "-final-report.md":
                            saved = max(saved or ("", ""), (when, sid))
    if saved:
        return saved[1], "saved the final report"
    if started:
        return started[1], "typed the build line"
    return None, "not found"


def stamp(plan):
    sid = os.environ.get("CLAUDE_CODE_SESSION_ID")
    if not sid:
        sys.exit("No conversation ID in this terminal; nothing was recorded.")
    with open(plan) as f:
        text = f.read()
    block = (HEADING + "\n\nConversation ID: " + sid + "\nRecorded: "
             + datetime.date.today().isoformat()
             + "\n(The builder sends its report back to this conversation for /intent-check."
             + " Keep this section when revising the plan.)\n")
    old = re.compile(re.escape(HEADING) + r"\n.*?(?=\n## |\Z)", re.S)
    text = old.sub(lambda _: block, text, count=1) if old.search(text) \
        else text.rstrip("\n") + "\n\n" + block
    with open(plan, "w") as f:
        f.write(text)
    print("Recorded conversation " + sid + " in " + plan)


def find(plan):
    with open(plan) as f:
        m = re.search(re.escape(HEADING) + r"\n.*?Conversation ID: (" + UUID + ")", f.read(), re.S)
    sid, how = (m.group(1), "recorded in the plan") if m else (earliest_mention(plan), "guessed")
    report(sid, how)


def report(sid, how):
    out = {"conversation_id": sid, "how_known": how}
    if not sid:
        out["state"] = "unknown"
    elif sid == os.environ.get("CLAUDE_CODE_SESSION_ID"):
        out["state"] = "this_terminal"
    else:
        terminals = open_terminals()
        match = [t for t in terminals if t["sessionId"] == sid]
        if match:
            t = match[0]
            started = datetime.datetime.fromtimestamp(t["startedAt"] / 1000)
            same = [x for x in terminals if x.get("name") == t.get("name")]
            out.update(state="open", name=t.get("name"), folder=t.get("cwd"),
                       started=started.strftime("%Y-%m-%d %H:%M"), status=t.get("status"),
                       terminals_with_this_name=len(same))
        else:
            path = transcript(sid)
            out["state"] = "closed" if path else "not_on_this_computer"
            if path:
                out["folder"] = folder_of(path)
    print(json.dumps(out, indent=2))


def wait(path, minutes):
    end = time.time() + float(minutes) * 60
    last = None
    while time.time() < end:
        try:
            st = os.stat(path)
            now = (st.st_size, st.st_mtime)
        except OSError:
            now = None
        # Same non-zero size on two looks in a row: the writer has finished.
        if now and now[0] and now == last:
            print("READY " + path)
            return
        last = now
        time.sleep(5)
    print("NOT THERE after " + str(minutes) + " minutes: " + path)
    sys.exit(1)


if __name__ == "__main__":
    args = sys.argv[1:]
    if len(args) == 2 and args[0] == "stamp":
        stamp(args[1])
    elif len(args) == 2 and args[0] == "find":
        find(args[1])
    elif len(args) == 2 and args[0] == "find-builder":
        report(*builder_of(args[1]))
    elif len(args) == 3 and args[0] == "wait":
        wait(args[1], args[2])
    else:
        sys.exit(__doc__)
