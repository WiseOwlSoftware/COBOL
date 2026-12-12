## 2026-12-12 - four step notes of the PB1754 campaign wait on this note

The examination of seven restructuring notes (DEVLOG entry "Seven restructuring notes examined") split kb/Work PB6470 and
PB6375 into steps. Four of the steps edit or re-home members that stored 1985 code reads name, so each is read-first and
declares `blocked_by` this note: PB7044 (`FileSectionBinder`, 3 rows owed), PB7045 (`FileCollatingResolver`, 6 rows), PB7046
(`FileResolver`, the rows that name `ResolveFiles`) and PB7049 (`ClassOfPlace` and `IsIntegerOperand`, 13 rows).

What the planner check has to tell apart, measured in that examination on origin/main d491e69e3f
(`E:\COBOL-coord\scratch\acct1-pre\examine-r3-seven\`):

- A file the change renames with its members untouched keeps every read by a re-site (kb/Work PB6832): a bare rename of
  `FileControlBinder.IoControl.cs` listed 28 rows, all RE-SITE. A plain implementer can take such a group.
- A member re-homed with the text its read saw is a re-site (kb/Work PB6614).
- A member whose text changed since the pin and that moves to another file, a member declared more than once, and a read
  that names a file with no member are owed a re-read. Those groups need the dispatch that carries the reader and the
  refuter.

`python scripts/spec/code_read_landing.py --rev <head> --base origin/main` already prints the two classes apart (RE-SITE
and RE-READ) for a change that exists. The planner needs the same answer for a move that does not exist yet.
