#!/bin/bash
# RETIRED 2026-12-24. This file does nothing on purpose.
#
# It used to scan every message the user sent for wording that often means a bug ("why is",
# "missing", "broken"...) and make the session ask "Are you reporting a bug?", holding code
# edits until the answer. Owner, 2026-12-24: "Please remove this bug checker. it is just
# wasting time and causing false alarms."
#
# The rule it enforced (no cause without evidence, no fix before approval) now lives only as
# a written rule: ~/Sites/CLAUDE.md, Bug Investigation Checklist item 8, and the /evidence
# skill, which is still there to run by hand.
#
# Why the file still exists: terminals opened before the removal, and any Mac set up with an
# older scripts/setup.sh, still call this path on every message. An empty script keeps them
# quiet; a deleted one would show them an error each time. Delete it once no settings.json
# names it. The old version is in git history (commit 997160e and earlier).
cat > /dev/null
exit 0
