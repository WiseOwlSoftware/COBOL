- **D-85-USE-FILE-NAME-SCOPE — at COBOL-85 a USE statement that names a file excludes that file from the open-mode USE
  statements of its own program only.**
  This entry speaks for COBOL-85, and for sequential, relative and indexed files alike.
  <!-- maintainers: Row `1985-GR-VIII.4.8.4-4` and its sequential and indexed siblings. --> Two rules say that a
  USE statement naming a file shuts the open-mode USE statements out of that file:
  - `§1985:VIII.4.8.4 GR4`: "When file-name-1 is specified explicitly, no other USE statement applies to file-name-1.";
  - `§1985:VIII.4.8.4 GR5b` (and c, d, e): an INPUT procedure runs for any file open in the input mode "except those files
    referenced by file-name-1 in another USE statement specifying the same condition".

  The I-O modules do not say whether "another USE statement" includes a USE GLOBAL statement of a containing program. The
  Inter-Program Communication module ranks the candidates across programs: "only the first qualifying declarative will be
  selected for execution", first "the declarative within the program that contains the statement which caused the
  qualifying condition" (`§1985:X.5.5.4 GR1`, `GR1a`). Read one way, a container's `USE GLOBAL ... ON FG` is "another USE
  statement" that removes FG from the contained program's own `USE ... ON INPUT`, so the container's procedure runs.
  Read the other way, the exclusion works within one program's declaratives, the contained program's INPUT procedure
  qualifies, and GR1a selects it first. The 1985 text excludes neither reading.

  This compiler takes the second reading: the exclusion is scoped to one program. The ISO text decides it (the order of precedence starts with the text of the standard). ISO 2023 writes the scope out. A declarative
  "is selected for execution by analyzing the USE statements in the source element", file-name USE statements before
  open-mode ones, and only when none qualifies does the search move to the containing element
  (`§2023:14.9.49.4 GR3a`, `GR4`). "Within a given procedure division, a USE statement specifying file-name-1 takes
  precedence over any USE statements specifying an INPUT, OUTPUT, I-O, or EXTEND phrase" (`§2023:14.9.49.4 GR5`).

  The behavior is the same at every edition. A program's USE statements that name a file are tried before its open-mode
  ones; when the search moves outward, a container's GLOBAL open-mode USE statements leave out only the files that this
  container's own USE statements name. <!-- maintainers: `UseTierEmitter#EmitScopeTiers` and `ProgramClassEmitter#EmitRunGlobalUse`. --> A contained
  program's `USE ... ON INPUT` beside its container's `USE GLOBAL ... ON FG` (OPEN INPUT of a missing FG) prints
  `INNER-INPUT-USE SG=35` at `--std 85` and at `--std 2023`.
