*>--- conformance-case
*> id: scr-sr-elementary-item-at-level-0
*> rules: [2002-SR-13.15.2-5, 2014-SR-13.17.2-5, SR-13.17.3-5, 2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6,
*>    SR-13.18.33.3-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-elementary-item-at-level-0-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.15.2 SR5: "Level-number shall be a number from 1 through 49." A refusal: an elementary screen item has
*> the level-number 00, less than the least of the range. The level-number rule gives a screen description entry the
*> same range (§2002:13.16.31.2 SR6, §2014:13.18.33.2 SR6, §2023:13.18.33.3 SR6: "Screen description entries shall
*> have level-numbers 1 through 49."), so no elementary screen item breaks one of the two alone. Nothing else in the
*> program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR5, §2023:13.17.3 SR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX011.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    00  LINE 2 COLUMN 1 VALUE "B". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
