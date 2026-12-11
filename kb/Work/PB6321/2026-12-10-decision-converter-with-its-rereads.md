## PB6321 decision (2026-12-10): `ElementaryMoveConverter` ships with its five 1985 re-reads; not a branch of this lane

Status stays `half`: `MovedRecordBuilder` landed (2026-12-03 addendum); the converter is the one step left. The 2026-12-03
measurement stands and binds the order: the members `ConvertSource` and `AllLiteralNumber` differ from the text the five 1985 reads
saw (`1985-GR-IV.4.3.6-1`, `-2`, `-3`, `1985-GR-VI.5.6.4-2`, `1985-GR-VI.6.17.4-2`), so a move is refused by `code_read_landing`
until a reader and an independent refuter re-read them (`code_reads.py plan --edition 1985`, `import --replace`); `CharacterStore`
alone is a pure move (`resite`). Decision for the slice: one group, dispatched as read-first: (1) the two agents re-read the five
rows at the head the move produces, (2) the seam `ElementaryMoveConverter.ConvertSource` keeps its name (26 inventory anchors keep
their word), (3) one retire-and-name `record_verdicts` batch per inventory directory, (4) the 9 design documents and the comments
that name `MoveEmitter.ConvertSource`. This implementer cannot supply the second agent; so it is the next wave's group, owner the
extract wave of DESIGN-architecture-review §8.3. The tag stays 1985: the five re-reads are 1985 code reads.
