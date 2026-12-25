*>--- conformance-case
*> id: scr-sr-occurs-with-a-descending-key
*> rules: [2002-SR-13.16.36.2-10, 2014-SR-13.18.38.2-11, SR-13.18.38.3-11]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-with-a-descending-key-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.36.2 SR10: "An OCCURS clause specified in a screen description entry shall be a format 1 OCCURS clause
*> without any optional phrases." A refusal: the OCCURS clause of the screen item SCR-T has the KEY phrase, written
*> DESCENDING. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR11, §2023:13.18.38.3 SR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX119.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  SCR-T LINE PLUS 1 COLUMN 1 VALUE "ABC" OCCURS 3 TIMES DESCENDING KEY IS SCR-T. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
