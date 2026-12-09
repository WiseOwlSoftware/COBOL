# PB6385 — not part of the FileRegistry group; it is the PB4991 citation view (wave 20262246 group D)

**Not made, and why.** The planner put this note in a group with the FileRegistry notes (PB6518, PB6521 through PB6524, PB6543,
PB6547 and PB6549) because their file sets overlap in `src/WiseOwl.Cobol.Editions/EditionInfo.cs`. They share no mechanism.
This note's target is a generated per-edition citation table built from the lineage chains. Every diagnostic would then name
its 2023 rule id once, and `EditionInfo.Cite` would resolve that id for the edition in force. The change deletes the hand map
`StringUnstringBinder.Sr` and the hand-written `§1985:` arms passed to `EditionInfo.Cite`: about 634 arms in 99 Compiler files and
426 in `WiseOwl.Cobol.Editions`, by the R2 count. It also carries out PB5922 (the 2002 and 2014 directions) without a second
hand sweep. The design that generates the table is still an open decision, kb/Work PB4991, which derives every per-edition view
from the chains. So this note is a compiler-wide data-ize wave of its own. Its planning should be:

- one wave;
- this note's file set only (`python scripts/arch/member_index.py --note PB6385`);
- after PB4991's chain view exists, or with its first slice: the derived citation table and its drift test against the lineage store.

Doing it inside a runtime I/O group would have added a second mechanism to that group's branch.
