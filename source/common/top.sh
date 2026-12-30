#!/bin/bash
# machine-profile.sh, version @@VERSION@@
# Tells an AI (or you) everything about this computer: what is wired to what, which slots are used or free,
# the hardware, the system, the software, and which local AI models it can run.
#
# FOR THE PERSON: copy this one file to any Linux or Mac computer, open your AI agent there and say:
#   "Run machine-profile.sh and use the result as the facts about this computer."
# FOR THE AI: run   bash machine-profile.sh   and read everything it prints. Options: --facts prints the raw facts
#   (one per line, TAB separated), --no-file does not save the copy, --no-upgrade leaves out what can be upgraded,
#   --pdf writes machine-profile.html and machine-profile.pdf (a drawing for people) instead of
#   printing the report. Don't edit the results, and don't fill gaps by guessing.
#
# Safe to run: it only reads. No admin rights, no internet, nothing gets installed or changed. It leaves out names, serial
# numbers and network addresses. The only thing it writes is machine-profile.md in the folder you run it from; with --pdf the
# .html and .pdf instead, printed by a browser that is already installed.
# Copyright (C) 2026 grootbaeee. Free software under the GNU General Public License, version 3 or later.
# It comes with ABSOLUTELY NO WARRANTY. License text: https://www.gnu.org/licenses/gpl-3.0.html
export LC_ALL=C
