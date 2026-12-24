*>--- conformance-case
*> id: pb556-value-when-set-false-at-non-88
*> rules: [SR-13.18.63.3-33, 2014-SR-13.18.63.2-28,
*>    2002-SR-13.16.61.2-25]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb556-value-when-set-false-at-non-88-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR33: "Formats 3 and 5 may be specified only when
      *> the level-number of the subject of the entry is 88."
      *> (§2002:13.16.61.2 SR25 and §2014:13.18.63.2 SR28 say the same.)
      *> This leg: format 3 (the WHEN SET TO FALSE phrase) at level 01.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB556WSF01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 1 WHEN SET TO FALSE IS 0. *> <<
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
