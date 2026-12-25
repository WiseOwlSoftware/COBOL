*>--- conformance-case
*> id: scr-sr-screen-entry-at-level-66
*> rules: [2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6, SR-13.18.33.3-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-screen-entry-at-level-66-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.31.2 SR6: "Screen description entries shall have level-numbers 1 through 49." A refusal: the second
*> entry of the screen record has the level-number 66, which is that of an entry with the RENAMES clause in the other
*> sections of the data division; its clauses are those of a screen description entry. The entry breaks the range of
*> an elementary screen item too (§2002:13.15.2 SR5, §2014:13.17.2 SR5, §2023:13.17.3 SR5), which is the same range.
*> Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.33.2 SR6, §2023:13.18.33.3 SR6.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX013.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    66  LINE 2 COLUMN 1 VALUE "B". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
