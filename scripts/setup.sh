#!/usr/bin/env bash
# One-time (and safe-to-repeat) setup of these agents and skills on a teammate's Mac.
#
# What it does:
#   1. Links every skill folder and agent file into ~/.claude/skills and ~/.claude/agents,
#      one link per item, so your own unrelated skills stay where they are.
#   2. Links ~/Sites/CLAUDE.md (the shared coding rules) to claude-md/sites/CLAUDE.md.
#   3. Adds the two evidence hooks to ~/.claude/settings.json (bug report -> no app-code
#      edits until you reply).
#   4. Turns on this repo's commit hook (rebuilds the README tables).
# Anything already in the way is MOVED to ~/.claude/setup-backup-<time>/, never deleted.
# Running it again changes nothing that is already set up, and picks up new skills.
#
# WHY links and not copies: a copy stops getting updates. On 2026-11-25 a copy of these
# files was committed into the KindraApp repo; by 2026-12-14, 27 of 43 were out of date.
# With links, `git pull` in this repo updates every tool at once, and lessons a skill writes
# land in this repo, ready to send back as a pull request.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
EXPECTED="$HOME/claude-pipeline-agents"
CLAUDE_DIR="$HOME/.claude"
BACKUP="$CLAUDE_DIR/setup-backup-$(date +%Y%m%d-%H%M%S)"
moved=0

say()  { printf '%s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }

# The skills and agents refer to ~/claude-pipeline-agents by name (lessons are written there).
if [ "$REPO" != "$EXPECTED" ]; then
  warn "this repo is at $REPO, but the tools expect $EXPECTED."
  warn "Move it there (mv \"$REPO\" \"$EXPECTED\") and run this again."
  exit 1
fi

for tool in git jq python3; do
  command -v "$tool" >/dev/null 2>&1 || { warn "'$tool' is not installed. Install it (brew install $tool) and run this again."; exit 1; }
done
command -v gh >/dev/null 2>&1 || warn "'gh' (GitHub CLI) is not installed. /pr-review, /wrap and /next need it: brew install gh, then gh auth login."

# Move whatever is at $1 out of the way, unless it is already the right link.
make_link() {
  local src="$1" dest="$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return 0
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$BACKUP"
    mv "$dest" "$BACKUP/"
    say "  moved old $(basename "$dest") to $BACKUP/"
    moved=$((moved + 1))
  fi
  ln -s "$src" "$dest"
  say "  linked $dest"
}

mkdir -p "$CLAUDE_DIR/skills" "$CLAUDE_DIR/agents"

say "Skills:"
for d in "$REPO"/skills/*/; do
  d="${d%/}"
  [ -f "$d/SKILL.md" ] || continue
  make_link "$d" "$CLAUDE_DIR/skills/$(basename "$d")"
done

say "Agents:"
for f in "$REPO"/agents/*.md; do
  make_link "$f" "$CLAUDE_DIR/agents/$(basename "$f")"
done

# Claude Code reads CLAUDE.md files from every folder above the one you work in, so this
# applies the shared rules to every repo you keep under ~/Sites.
say "Shared rules:"
mkdir -p "$HOME/Sites"
make_link "$REPO/claude-md/sites/CLAUDE.md" "$HOME/Sites/CLAUDE.md"

say "Hooks:"
SETTINGS="$CLAUDE_DIR/settings.json"
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
# Keep the FIRST pre-setup copy; a later run must not overwrite it with an already-set-up file.
[ -f "$SETTINGS.before-setup" ] || cp "$SETTINGS" "$SETTINGS.before-setup"
python3 - "$SETTINGS" "$REPO" <<'PY'
import json, sys
path, repo = sys.argv[1], sys.argv[2]
with open(path) as f:
    s = json.load(f)
hooks = s.setdefault("hooks", {})
# The automatic "Are you reporting a bug?" check was removed on 2026-12-24 (owner: "it is
# just wasting time and causing false alarms"). Take its two hooks out of a settings file
# that an earlier run of this script put them in.
retired = ("/hooks/evidence-trigger.sh", "/hooks/evidence-edit-guard.sh")
for event in list(hooks):
    kept_groups = []
    for g in hooks[event]:
        before = g.get("hooks", [])
        after = [h for h in before if not str(h.get("command", "")).endswith(retired)]
        if len(after) != len(before):
            print(f"  {event}: removed the retired bug-question check")
        if after or not before:
            g["hooks"] = after
            kept_groups.append(g)
    hooks[event] = kept_groups
# No hooks are installed by this script today. Add (event, matcher, command, message) here.
wanted = []
for event, matcher, cmd, msg in wanted:
    groups = hooks.setdefault(event, [])
    if any(h.get("command") == cmd for g in groups for h in g.get("hooks", [])):
        print(f"  {event}: already set")
        continue
    group = {"hooks": [{"type": "command", "command": cmd, "timeout": 5, "statusMessage": msg}]}
    if matcher:
        group["matcher"] = matcher
    groups.append(group)
    print(f"  {event}: added {cmd.rsplit('/', 1)[-1]}")
with open(path, "w") as f:
    json.dump(s, f, indent=2)
    f.write("\n")
PY
say "  (your settings from before the first setup are in $SETTINGS.before-setup)"

git -C "$REPO" config core.hooksPath .githooks

say ""
say "Done. Open a NEW Claude Code session to pick everything up."
[ "$moved" -gt 0 ] && say "$moved old item(s) were moved to $BACKUP/ — look there before deleting anything."
if ! git -C "$REPO" remote get-url upstream >/dev/null 2>&1; then
  say "Next: git -C \"$REPO\" remote add upstream https://github.com/KindraGina/agents-for-dependable-coding.git"
fi
