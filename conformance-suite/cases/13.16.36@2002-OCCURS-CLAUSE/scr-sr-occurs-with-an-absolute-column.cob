*>--- conformance-case
*> id: scr-sr-occurs-with-an-absolute-column
*> rules: [2002-SR-13.16.36.2-13, 2014-SR-13.18.38.2-14, SR-13.18.38.3-14]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-with-an-absolute-column-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.36.2 SR13: "If a screen description entry that includes the OCCURS clause also contains the COLUMN
*> clause, then the COLUMN clause shall include the PLUS or MINUS phrase, unless the screen description entry also
*> includes a LINE clause with a PLUS or MINUS phrase." A refusal: the entry with the OCCURS clause has a COLUMN
*> clause without PLUS or MINUS and no LINE clause. Nothing else in the program is wrong. A compiler that accepts it
*> fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR14, §2023:13.18.38.3 SR14.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX033.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  COLUMN 5 VALUE "AB" OCCURS 3 TIMES. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
