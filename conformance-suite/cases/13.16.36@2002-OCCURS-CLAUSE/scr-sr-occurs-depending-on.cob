*>--- conformance-case
*> id: scr-sr-occurs-depending-on
*> rules: [2002-SR-13.16.36.2-10, 2014-SR-13.18.38.2-11, SR-13.18.38.3-11]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-depending-on-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.36.2 SR10: "An OCCURS clause specified in a screen description entry shall be a format 1 OCCURS clause
*> without any optional phrases." A refusal: the OCCURS clause of the screen item has the DEPENDING phrase, which only
*> format 2 has. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR11, §2023:13.18.38.3 SR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX027.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 2.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 VALUE "ABC" OCCURS 1 TO 3 TIMES DEPENDING ON WS-N. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
