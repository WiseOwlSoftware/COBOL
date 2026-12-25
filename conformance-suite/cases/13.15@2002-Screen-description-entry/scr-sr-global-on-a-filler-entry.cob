*>--- conformance-case
*> id: scr-sr-global-on-a-filler-entry
*> rules: [2002-SR-13.15.2-2, 2014-SR-13.17.2-2, SR-13.17.3-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-global-on-a-filler-entry-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR2: "If the GLOBAL clause is specified, the screen-name format of the entry-name clause shall be
*> specified and level-number shall be 1." A refusal: the level-1 entry with the GLOBAL clause is named FILLER, the
*> other format of the entry-name clause. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR2, §2023:13.17.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX004.
DATA DIVISION.
SCREEN SECTION.
01  FILLER GLOBAL. *> <<
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
