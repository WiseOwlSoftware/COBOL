**Account 1's decision on the IL printer's size (plan r2 section 4.2, the after-P3 report-back).**

The rule: report back when the IL printer for the pilot nodes is more than 1.5 × the 1,212 lines of the lowering it
replaces, which is 1,818 lines.

The measurement: `src/WiseOwl.Cobol.Backend.Cil/Printing/*.cs` holds 1,985 lines at the P3 checkpoint (merge 13b947a007), comments
included. That is 167 lines, about 9 %, over the limit.

**The decision: proceed.**

Why:
- The printer covers the program shell, whose conversion P2 left unfinished and P3 absorbed (this note's 2026-12-08
  checkpoint addendum). Plan r2 priced the printer for MOVE, SET, DISPLAY and termination only.
- The next package deletes the 1,212-line interim lowering with no shim. So the src change across P3 and that package
  is roughly 1,985 − 1,212 plus the checker and stack typing, a far smaller net than the converted shell it buys.
- PB6940's measured overrun (C = 11,732 against E = 3,700) already moved the family waves to re-estimate before each
  wave. This 9 % does not change that decision.

Condition: the next package reports the net src change after its deletion. A net increase of more than 1.5 × is a
report-back again.
