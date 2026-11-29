## Entry 4140 — 2026-11-29 10:58 PST — kb/Work PB6462, PB6463: two leads from train 20261129T180609Z

PB6462 files review finding R1-1 of PR #2164: `open_led` in `scripts/spec/work.py` reads a note whose cluster list omits itself as a campaign umbrella, but the register also uses `cluster` to point a follow-up at the defect it came from, so 34 notes (PB1068, PB940, PB2014, PB1320 and others) are held behind their follow-ups. The mechanism is one field with two meanings.

PB6463 files a wrong citation found by the PB6370 worker: three 14.6.2.3.2 INITIALIZE-option goldens (two PB6259, one PB3563) and PB6370 cite GR1 and tag `GR-14.6.2.3.2-1` for text that `cite.py --check` places under GRL2.1. The note names the sweep and the corrected tag form. No code or golden changed.

