*>--- conformance-case
*> id: scr-sr-group-item-at-level-0
*> rules: [2002-SR-13.15.2-3, 2014-SR-13.17.2-3, SR-13.17.3-3, 2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6,
*>    SR-13.18.33.3-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-group-item-at-level-0-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.15.2 SR3: "Level-number shall be a number from 1 through 48." A refusal: a group screen item has the
*> level-number 00, less than the least of the range. The level-number rule gives every screen description entry the same
*> lower bound (§2002:13.16.31.2 SR6, §2014:13.18.33.2 SR6, §2023:13.18.33.3 SR6: "Screen description entries shall have
*> level-numbers 1 through 49."), so no group screen item breaks one of the two alone. The subordinate item has the
*> level-number 10. A compiler that checks the level-number of elementary screen items only accepts it.
*> The later texts have the same rule: §2014:13.17.2 SR3, §2023:13.17.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SGRPL0.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-A.
        10  LINE 1 COLUMN 1 VALUE "A".
    00  SCR-G. *> <<
        10  LINE 2 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
