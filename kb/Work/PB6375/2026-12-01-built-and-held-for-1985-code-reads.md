**2026-12-01, wave 20262246 group B: the move was built and is held, because it owes 23 COBOL-85 code re-reads.**

The Target was built as commit f4d12b1b5e1f28e8ad1424801f405fc662878806 on branch `worktree-wf_31376f43-8da-2`. That commit adds
`Binding/OperandClass.cs`, moves into it the class law from `IntrinsicArgumentRules` and the category and integer readers
from `IntrinsicResultType`, and re-points every caller (72 files). It also re-points three drift tests, renames the
tolerated edge pairs to the moved type, re-sites 28 inventory rows and amends the DESIGN-architecture-review §8.3 design row. The build was 0/0, and
RepoDrift 271/271, Unit 31563/31563 and the conformance subset 2557/2557 all passed. `compare_oracle.py` on that head printed
`9 of 24071 cases differ`, and all 9 were the wave's ADDED goldens.

`python scripts/gate.py --audits-only` was RED on it: CODE READ LANDING. 23 stored code reads of edition 1985 name a moved
member (1985-SR-VI.6.13.3-4, 1985-SR-VI.6.17.3-5, 1985-SR-VI.6.21.3-4, 1985-SR-VI.6.21.3-7, 1985-SR-VII.4.7.3-5 and 18
1989-AR/RV-A.2 rows), and each is owed a re-read once the move lands (kb/Work PB6056, PB6090). Those re-reads are the
COBOL-85 lane's work (a reader and a refuter per row, then `code_reads.py import --replace`), which the owner gave to
account 2. So the commit was reverted on the branch (dfd44fa044) and this note stays open.

**For the next implementer:** cherry-pick f4d12b1b5e onto the current main. Re-run `python scripts/spec/work.py`-adjacent
checks and the RepoDrift inventory test, since the inventory batches in the commit are its output. Then carry the 23
re-reads (`python scripts/spec/code_reads.py plan --edition 1985` lists them) on the same branch, or wait until the 1985
lane has done them.
