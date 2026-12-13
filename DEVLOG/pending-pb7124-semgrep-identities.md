## PB7124: the semgrep baseline lists each finding by its identity, and a merge of two fixes is exact

`scripts/semgrep/baseline.json` held one count per invariant rule (`"wiseowl-cobol-no-biginteger": 17`), the shape
plain git merges wrongly (DESIGN-landing-pipeline.md section 5.4). Two branches that each fix a different finding both
write 16, git takes the one identical edit, the tree holds 15, and the next new finding passes at 16. e05db5fe32's own
`compare_counts`, run over that merge in a scratch repository, prints `OK wiseowl-cobol-no-biginteger: 16 -> 16`.

**The identity.** `verify.py` computes it from semgrep's own output: the rule its `check_id` ends with, the path
forward-slashed, the text between the result's byte offsets with each run of white space read as one space (semgrep
prints the matched lines only to a logged-in scan, so the text is read from the file), and the finding's ordinal among
the rule's findings in that file with that text. No line number: an edit above a finding moves no entry. Check 3 fails
on a finding no entry names and reports an entry no finding matches; `--update-baseline` drops those entries, keeps
the others' reasons, and adds one only with `--grow --reason`. The baseline is 22 entries, each with its reason,
migrated from one live scan (semgrep 1.189.0 at e05db5fe32, its results kept trimmed as
`scripts/semgrep/testdata/greenfield-scan.json`); no self-test runs semgrep.

**The merge.** Entries are written in one order and shape, so two branches that drop entries apart merge clean to a
file that lists neither, and adjacent drops conflict. Within a group of equal findings the ordinal is a count: two
branches that each fix one of a file's two `BigInteger` findings both drop ordinal 2 and the merge keeps ordinal 1.
`scripts/settle.py` gains the `semgrep-baseline` row (`verify.py --update-baseline` after every clean merge, proven a
shrink by verify.py's identity), which drops it.

**The pins.** `pins.json` declares the baseline with the new `findings` kind of `scripts/pin_growth.py`, which reads a
file at the base only where the base declares it with that kind, so the change that declares a pin lists each entry
with its reason. `RegistryShapeDriftTests` reads a pin of numbers alone as a count per name, the shape its census
missed because no count was named as one.

**The replay.** verify.py's self-test merges two such branches over the recorded scan in a scratch repository: the
merge lists 15 `no-biginteger` findings and neither fixed one, a new finding fails check 3, and the same merge of a
count per rule reads 16 and passes it.
