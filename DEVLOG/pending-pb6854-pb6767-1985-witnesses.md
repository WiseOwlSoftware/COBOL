## 1985 witnesses: the status store and record roots of PB6752's fix, and a critical USING OPEN status on SORT and MERGE

Two missing-witness notes, one root: conformance goldens at `--std 85`, no compiler change.

**PB6854.** The review of PB6752's train found two gaps in its goldens. (1) `pb6752-seq-write-rewrite-status` could not show a contained
statement's status reaching the container's FILE STATUS item: each WRITE or REWRITE followed an OPEN or READ that had set the item to 00 already, so
a store that never happened printed the same. The leg now sets the item to "ZZ" before every contained statement and adds a WRITE on a file
open INPUT (48, §1985:VII.1.3.5 GRL2.4g) and a REWRITE with no READ before it (43, GRL2.4c); its false header claim is true. (2) Five new
goldens: `pb6854-idx-key-in-non-global-record-85`, `pb6854-seq-larger-non-global-record-85`, `pb6854-seq-varying-depending-on-85`,
`pb6854-seq-linage-footing-operands-85`, `pb6854-seq-indirectly-contained-85`. Each was run under two mutations of
`DataBinder.GlobalOperandRoots`, built and restored: with the non-global record-roots line removed the first two crash (PlaceTable, exit 70) and the
other six goldens of the family still pass; with the else-arm's `ClauseOperandItems` line removed all eight crash, and the DEPENDING ON and
LINAGE goldens have no FILE STATUS clause so they crash on their own operand. The record-roots line matters only when a non-global 01 is the
record that describes the file's record area (the longest one: `SequentialIoEmitter.SentRecordImage` asks its Place), which is why the reviewer's probes
printed the same output. The doc comment on `GlobalOperandRoots` no longer says "below 2002".

**PB6767.** `pb6767-critical-using-open-terminates-85`: a SORT and a MERGE whose USING file is missing ('35'), each with and without a USE
procedure; expected from §1985:XI.4.4.4 GR9, §1985:XI.4.1.4 GR7 and D-SORT-IMPLICIT-TRANSFERS (a), (e): the USE runs once, the statement is
terminated, the status after it is '35', the GIVING file is untouched. Setting both USING-OPEN fatal cells of `SortEmitter.RuleFor` to Continue
turned it into a USE sequence 35, 47, 42 and a written GIVING file, so the golden pins the cells. The GIVING WRITE half is unreachable from 1985
source (the statuses that would fail it are refused at compile time or are host faults), so that cell stays with `SortTransferRuleDriftTests`.

Verified: `generate.py --check` GREEN, the conformance tests of the six new ids and PB6752's four passed (12 of 12), `coverage.py --edition 85
--record` re-recorded the points of the new tests.
