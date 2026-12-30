#!/usr/bin/env python3
"""Gives every Work Board card that has no number the next free one ("Card 412"), oldest card first.

WHY (Gina, 2026-12-30: "can update the work board so each card has a number and so you can see on
the card what prority level it is"): most cards are drafts, and GitHub gives drafts no number.
A number is never changed or reused. Safe to run again: numbered cards are skipped.

Usage: number-cards.py [--dry-run]     exit 3 = GitHub refused; run it again later
"""
import json, os, re, subprocess, sys, time

PROJECT = os.environ.get("BOARD_PROJECT_ID", "PVT_kwDOAdN4bc4BtCUB")
FIELD = "Card number"
COUNTER = os.path.expanduser("~/.cache/board-sync/last-card-number")  # shared with apply.sh
DRY = "--dry-run" in sys.argv


def gql(query):
    r = subprocess.run(["gh", "api", "graphql", "-f", "query=" + query], capture_output=True, text=True)
    try:
        d = json.loads(r.stdout)
    except ValueError:
        d = {}
    if r.returncode or d.get("errors") or not d.get("data"):
        print("GitHub refused: " + (r.stderr or r.stdout)[:300], file=sys.stderr)
        sys.exit(3)
    return d["data"]


def digits(text):
    m = re.search(r"\d+", text or "")
    return int(m.group()) if m else 0


field = gql('{node(id:"%s"){... on ProjectV2{field(name:"%s"){... on ProjectV2Field{id}}}}}' % (PROJECT, FIELD))["node"]["field"]
if not field:
    sys.exit('the board has no "%s" field' % FIELD)

cards, after = [], ""
while True:
    page = gql('{node(id:"%s"){... on ProjectV2{items(first:100%s){pageInfo{hasNextPage endCursor} nodes{id fullDatabaseId '
               'fieldValueByName(name:"%s"){... on ProjectV2ItemFieldTextValue{text}}}}}}}' % (PROJECT, after, FIELD))["node"]["items"]
    cards += page["nodes"]
    if not page["pageInfo"]["hasNextPage"]:
        break
    after = ', after:"%s"' % page["pageInfo"]["endCursor"]

last = max([digits((c["fieldValueByName"] or {}).get("text")) for c in cards] or [0])
if os.path.exists(COUNTER):
    last = max(last, digits(open(COUNTER).read()))
todo = sorted((c for c in cards if not c["fieldValueByName"]), key=lambda c: int(c["fullDatabaseId"]))
print("%d cards, %d without a number, next is Card %d" % (len(cards), len(todo), last + 1))
if DRY:
    sys.exit(0)
for i in range(0, len(todo), 40):
    parts = []
    for n, c in enumerate(todo[i:i + 40]):
        last += 1
        parts.append('f%d: updateProjectV2ItemFieldValue(input:{projectId:"%s", itemId:"%s", fieldId:"%s", value:{text:"Card %d"}}){clientMutationId}'
                     % (n, PROJECT, c["id"], field["id"], last))
    gql("mutation{%s}" % " ".join(parts))
    os.makedirs(os.path.dirname(COUNTER), exist_ok=True)
    open(COUNTER, "w").write(str(last))
    time.sleep(3)
print("numbered: %d" % len(todo))
