## Notes filed from the PB6562 and PB6574 reports

Filed two open work notes and one addendum. PB6593: coverage self-test case 21's last expectation cannot fail, because `T.measure` stays patched to the stale parse, so the check-before-parse ordering of `coverage.py --verify` is unwitnessed. PB6594: seven PB6574 MAX/MIN tests pass on GnuCOBOL but are not in `baselines/gnucobol.json` (verified absent on main). PB5977 addendum: `IntrinsicBinder.cs` and `RuntimeApi.cs` are also unreadable to semgrep and not in `WHOLE_FILE_UNREADABLE`, on base 252629e878. No code changed.
