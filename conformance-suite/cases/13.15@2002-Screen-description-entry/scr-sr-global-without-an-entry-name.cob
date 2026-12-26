*>--- conformance-case
*> id: scr-sr-global-without-an-entry-name
*> rules: [2002-SR-13.15.2-2, 2014-SR-13.17.2-2, SR-13.17.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-global-without-an-entry-name-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.15.2 SR2: "If the GLOBAL clause is specified, the screen-name format of the entry-name clause shall be
*> specified and level-number shall be 1." A refusal: the level-1 entry with the GLOBAL clause has no entry-name
*> clause. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR2, §2023:13.17.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX010.
DATA DIVISION.
SCREEN SECTION.
01  GLOBAL. *> <<
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
