*>--- conformance-case
*> id: scr-sr-value-zero-length-without-a-picture
*> rules: [SR-13.17.3-10, 2014-SR-13.17.2-10]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: scr-sr-value-zero-length-without-a-picture-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.17.3 SR10: "The PICTURE clause may be omitted when an alphanumeric, boolean, or national literal that is
*> not a zero-length literal is specified in the VALUE clause." A refusal: the screen item has no PICTURE clause and
*> the literal of its VALUE clause is the zero-length alphanumeric literal. Nothing else in the program is wrong. A
*> compiler that accepts it fails.
*> The earlier text has the same rule: §2014:13.17.2 SR10. The text of 2002 does not have it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX047.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 VALUE "". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
