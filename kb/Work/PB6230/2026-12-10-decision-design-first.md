## PB6230 decision (2026-12-10): a design slice precedes the code slices; not taken in this branch

The 2026-12-03 addendum measured it: 27 files and two design documents (`STRING_OPS_DESIGN.md`, `DESIGN-binder-bound-tree.md`).
Re-read on this tree, the two mechanisms are unchanged (`CorrespondingHoist` and `BoundCorresponding.PairIdentification` in the
bound tree; `PlaceIdentification.Freeze`, `IdentifyInto`, `IdentifyAgain` and `StringEmitter.IdentifyOperands` at emit time). Decision:
the bound shape of an identification point is designed first (a bound step that anchors an identified place on a `MethodLocal`,
generalizing `CorrespondingHoist`), recorded in `DESIGN-binder-bound-tree.md`; then the statements move one family per commit in the
order STRING and UNSTRING, INSPECT, INITIALIZE, INVOKE and CALL, the communication statements, the debug triggers, each proven by
`compare_oracle.py`. The 1985 re-identification rule (§1985:VI.6.19.4 GR2) is already implemented by both mechanisms and is
pinned by the existing goldens, so the slices change no 1985 behavior; the tag stays because they re-site 1985 code reads
(`PlaceIdentification` members are named by them) and each slice's oracle run is 1985 evidence. Owner: the unify wave of
DESIGN-architecture-review §8.1 (1).
