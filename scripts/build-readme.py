#!/usr/bin/env python3
"""Rebuild the agent and skill tables in README.md from the real files.

The tables sit between <!-- BEGIN GENERATED ... --> and <!-- END GENERATED ... -->
markers. Everything outside the markers is hand-written and left alone.

  python3 scripts/build-readme.py          rewrite README.md if it is out of date
  python3 scripts/build-readme.py --check  exit 1 if README.md is out of date, write nothing

Runs on every commit through .githooks/pre-commit.

Why (2026-11-30): the tables were typed by hand and last touched 2026-08-25. By
November, 13 of 28 skills and 8 of 21 agents were missing, including /quick and
/waterfall, and the owner could not find new skills on the repo's front page.
A new skill is by definition absent from a hand-typed list.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Which heading each skill or agent sits under. Anything not named here still
# appears, under the last group, so a new file can never be left out.
SKILL_GROUPS = [
    ("Build a change, start to finish", ["quick", "cascade", "cascade-light", "waterfall", "pipeline", "pipeline-light", "pipeline-audit"]),
    ("Plans", ["plan", "finalize-plan", "review-plan", "intent-check"]),
    ("Code review and checking", ["review-code", "verify", "critique", "pr-review", "review", "evidence"]),
    ("Runbooks", ["finalize-runbook", "review-runbook"]),
    ("Mobile app builds", ["build-app"]),
    ("Keeping track of work", ["next", "wrap", "board-sync", "tldr"]),
    ("Other skills", []),
]
AGENT_GROUPS = [
    ("Plan", ["plan-creator", "plan-reviewer", "plan-reviewer-2", "plan-reviewer-3"]),
    ("Build and check", ["plan-coder", "verification-auditor", "code-quality-reviewer", "code-quality-reviewer-2", "test-reviewer", "test-reviewer-2"]),
    ("Lessons", ["lesson-learner", "lesson-evaluator"]),
    ("Runbooks", ["runbook-reviewer"]),
    ("Mobile app builds", ["build-prereq-auditor", "commit-state-auditor", "env-var-auditor", "sentry-config-auditor", "build-log-analyzer", "build-postmortem-updater"]),
    ("Other agents", []),
]


def frontmatter(path):
    """Return the name/description lines from the --- block at the top of a file."""
    out = {}
    with open(path, encoding="utf-8", errors="replace") as f:
        lines = f.read().split("\n")
    if not lines or lines[0].strip() != "---":
        return out
    for line in lines[1:]:
        if line.strip() == "---":
            break
        m = re.match(r"^([A-Za-z_-]+):\s*(.*)$", line)
        if m:
            out[m.group(1)] = m.group(2).strip().strip('"')
    return out


def cell(text):
    """Make text safe inside a markdown table cell."""
    text = text.replace("&lt;", "<").replace("&gt;", ">")
    text = re.sub(r"\s+", " ", text).strip()
    return text.replace("|", "\\|")


def split_usage(name, desc):
    """Pull the 'Usage: /x ...' tail off a description, if it has one."""
    m = re.search(r"\s*Usage\s*(?::|-)\s*(.+)$", desc)
    if not m:
        return desc, "/" + name
    usage = m.group(1).strip().rstrip(".")
    usage = re.split(r"\.\s+(?=[A-Z])", usage)[0]  # stop at the next sentence
    return desc[: m.start()].strip(), usage


def shorten(desc, limit=280):
    """Keep whole sentences up to roughly `limit` characters."""
    if len(desc) <= limit:
        return desc
    out = ""
    for s in re.split(r"(?<=[.!?])\s+", desc):
        if out and len(out) + len(s) + 1 > limit:
            break
        out = (out + " " + s).strip()
    return out or desc[:limit].rsplit(" ", 1)[0] + "…"


def grouped(items, groups):
    """Yield (heading, [names]) with unlisted names collected under the last heading."""
    placed = {n for _, names in groups for n in names}
    extra = sorted(n for n in items if n not in placed)
    for i, (heading, names) in enumerate(groups):
        names = [n for n in names if n in items]
        if i == len(groups) - 1:
            names += extra
        if names:
            yield heading, names


def skills_block():
    items = {}
    sdir = os.path.join(ROOT, "skills")
    for name in sorted(os.listdir(sdir)):
        path = os.path.join(sdir, name, "SKILL.md")
        if os.path.isfile(path):
            items[name] = frontmatter(path).get("description", "")
    lines = [f"{len(items)} skills. This list is built from the skill files on every commit; do not edit it by hand.", ""]
    for heading, names in grouped(items, SKILL_GROUPS):
        lines += [f"### {heading}", "", "| Skill | How to run it | What it does |", "|-------|---------------|--------------|"]
        for n in names:
            desc, usage = split_usage(n, items[n])
            lines.append(f"| [`/{n}`](skills/{n}/SKILL.md) | `{cell(usage)}` | {cell(shorten(desc)) or '(no description)'} |")
        lines.append("")
    return "\n".join(lines).rstrip()


def agents_block():
    items = {}
    adir = os.path.join(ROOT, "agents")
    for fn in sorted(os.listdir(adir)):
        if fn.endswith(".md"):
            fm = frontmatter(os.path.join(adir, fn))
            items[fm.get("name") or fn[:-3]] = (fn, fm.get("description", ""))
    lines = [f"{len(items)} agents. This list is built from the agent files on every commit; do not edit it by hand.", ""]
    for heading, names in grouped(items, AGENT_GROUPS):
        lines += [f"### {heading}", "", "| Agent | Role |", "|-------|------|"]
        for n in names:
            fn, desc = items[n]
            lines.append(f"| [`{n}`](agents/{fn}) | {cell(shorten(desc)) or '(no description)'} |")
        lines.append("")
    return "\n".join(lines).rstrip()


def replace_block(text, key, body):
    begin = f"<!-- BEGIN GENERATED {key} -->"
    end = f"<!-- END GENERATED {key} -->"
    if begin not in text or end not in text:
        sys.exit(f"build-readme: README.md is missing the markers for '{key}'. Put back:\n{begin}\n{end}")
    a = text.index(begin) + len(begin)
    b = text.index(end)
    return text[:a] + "\n" + body + "\n" + text[b:]


def main():
    path = os.path.join(ROOT, "README.md")
    with open(path, encoding="utf-8") as f:
        old = f.read()
    new = replace_block(old, "agents", agents_block())
    new = replace_block(new, "skills", skills_block())
    if new == old:
        return 0
    if "--check" in sys.argv:
        print("build-readme: README.md is out of date. Run: python3 scripts/build-readme.py")
        return 1
    with open(path, "w", encoding="utf-8") as f:
        f.write(new)
    print("build-readme: README.md updated from the agent and skill files.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
