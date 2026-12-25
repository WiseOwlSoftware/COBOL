*>--- conformance-case
*> id: scr-sr-from-a-zero-length-literal
*> rules: [SR-13.18.25.3-5, 2014-SR-13.18.25.2-5]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: scr-sr-from-a-zero-length-literal-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.25.3 SR5: "Literal-1 shall not be a zero-length literal." A refusal: the literal of the FROM clause is
*> the zero-length alphanumeric literal. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The earlier text has the same rule: §2014:13.18.25.2 SR5. The text of 2002 does not have it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX044.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM "". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
