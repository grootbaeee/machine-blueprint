# machine-profile.ps1, version @@VERSION@@ (Windows 10 and 11)
# Tells an AI (or you) everything about this computer: what is wired to what, which slots are used or free,
# the hardware, the system, the software, and which local AI models it can run.
#
# FOR THE PERSON: copy this one file to the Windows PC, open your AI agent there and say:
#   "Run machine-profile.ps1 and use the result as the facts about this computer."
# FOR THE AI: run   powershell -NoProfile -ExecutionPolicy Bypass -File machine-profile.ps1   and read everything it prints.
#   -Facts prints the raw facts (one per line, TAB separated), -NoFile does not save the copy,
#   -Pdf writes machine-profile.html and machine-profile.pdf (a drawing for people) instead of printing the report. Don't fill gaps by guessing.
#
# Safe to run: it only reads. No admin rights, no internet, nothing gets installed or changed. It leaves out names, serial
# numbers and network addresses. The only thing it writes is machine-profile.md in the folder you run it from; with -Pdf the
# .html and .pdf instead, printed by a browser that is already installed.
# Copyright (C) 2026 grootbaeee. Free software under the GNU General Public License, version 3 or later.
# It comes with ABSOLUTELY NO WARRANTY. License text: https://www.gnu.org/licenses/gpl-3.0.html
param([switch]$Facts, [switch]$NoFile, [switch]$Pdf, [switch]$Page, [switch]$NoUpgrade)
