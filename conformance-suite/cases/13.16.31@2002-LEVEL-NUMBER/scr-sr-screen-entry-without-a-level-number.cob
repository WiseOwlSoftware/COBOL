*>--- conformance-case
*> id: scr-sr-screen-entry-without-a-level-number
*> rules: [2002-SR-13.16.31.2-1, 2014-SR-13.18.33.2-1, SR-13.18.33.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-screen-entry-without-a-level-number-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.31.2 SR1: "A level-number is required as the first element in each data description or screen
*> description entry." A refusal: the second entry of the screen record opens with its screen-name and has no
*> level-number. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.33.2 SR1, §2023:13.18.33.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX042.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    SCR-B LINE 2 COLUMN 1 VALUE "B". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
