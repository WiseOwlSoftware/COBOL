# PB6401 addendum 2026-11-29: the landing checks belong in the audits READY requires

From PB6501 item 4 (wave 20262214 group A). On 2026-11-29 two trains carrying account 1's SymbolTable train A were each
GREEN and reviewed, then refused at `enqueue.py land` by `code_read_landing.py` (exit 6: 25 stored 1985 code reads named
code the move took away). A READY branch learns of a landing check only when a train it rides is refused. The audits this
note owes the implementer (the fail-fast set of `build-local.ps1`, or a `gate.py --audits-only`) must include the landing
checks of `enqueue.CHECKS` that read the branch alone: `devlog.py check`, `work.py check`, `rename_diagnostic_prefix.py
--check`, `rename_retired_names.py --check` and `spec/code_read_landing.py` (against origin/main). PB6501's landing makes a
refused train release its members (`train.refuse`), so the cost of a missed check is now one train, not every later one.

**Sites:** `scripts/gate.py` (the audits-only entry this note owes), `scripts/orchestrator/enqueue.py` (`CHECKS`, the list to
run), `.claude/agents/cobol-implementer.md` (step 8, the cheap audits).
