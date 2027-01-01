---
cells: ["`british-spelling`", "British spellings: `ORGANISATION`, `INITIALISE`, `INITIALISED`, `SYNCHRONISED`, `FOREGROUND-COLOUR`, `BACKGROUND-COLOUR`", "GnuCOBOL", "flagged", "`ORGANIZATION` (§2023:12.4.5.10), `INITIALIZE` and `INITIALIZED` (§2023:14.9.20), `SYNCHRONIZED` (§2023:13.18.55), `FOREGROUND-COLOR`, `BACKGROUND-COLOR` (§2023:13.18.23, §2023:13.18.4)"]
---
**Each word is the standard's word in its other spelling**, wherever that word can stand, and nothing else about the clause or statement changes. An edition that has not the standard's word has not
the other spelling: `FOREGROUND-COLOUR` needs COBOL-2002.

- **The words are not reserved.** In a program that declares one of them (`01 ORGANISATION PIC X.`, a paragraph `INITIALISE.`) the word is that name. Another program of the same source text keeps the
  standard's word. `SYNCHRONISED` after an index-name of an INDEXED BY phrase is the next index-name (§2023:13.18.38.2); where nothing refers to that index, a warning says so (COBOL9853).
- **Which spellings.** Those that GnuCOBOL 3.2 has and that existing programs write. Its plural and rarer relatives, such as `COLOURS`, are not here: no program was found that needs them.
