# PB6103 addendum 2026-12-01 - the same two cases red in two more reports (PB6548, PB6470)

Source: `E:/COBOL-coord/scratch/reports/w20262226a-PB6548-report.md`; `w20262249e-PB6470-report.md` (NEW DEFECTS 1).

- PB6548: `scripts/hooks/test_forbidden_commands.py` fails 2 of 400 on Linux/WSL (`git push` to the GitHub URL expected PASS);
  repro `bash scripts/linux-gate.sh --legs selftests`. The report guessed "environment-specific or pre-existing on main": it is.
- PB6470: the same two cases (`git push https://github.com/WiseOwlSoftware/COBOL x`, `--repo=`); the WSL clone's `origin` is a
  local path, so `forbidden_commands.py` (`this_remote`, line 263) reads GitHub as another repository. Evidence:
  `TestResults/linux-gate/selftests.log` at 347d01705. The report says it shares no root with its other lead.

Same mechanism as the note and its first addendum (`2026-12-01-selftests-leg-red-again-pb6229-pb6542.md`); no new note. Four
reports plus this two make six landings that met the red. It repeats for any branch whose diff touches a script until this
note lands.
