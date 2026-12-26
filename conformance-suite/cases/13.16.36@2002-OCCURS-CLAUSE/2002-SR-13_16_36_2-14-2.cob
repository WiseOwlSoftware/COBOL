*>--- conformance-case
*> id: 2002-SR-13_16_36_2-14-2
*> rules: [2002-SR-13.16.36.2-14, 2014-SR-13.18.38.2-15, SR-13.18.38.3-15]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-13_16_36_2-14-2-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.36.2 SR14: "If a screen description entry that includes the OCCURS clause also contains the LINE clause,
*> then the LINE clause shall include the PLUS or MINUS phrase, unless the screen description entry also includes a
*> COLUMN clause with a PLUS or MINUS phrase." A refusal: the entry has OCCURS and LINE 5, no PLUS or MINUS and no
*> COLUMN clause, so its three occurrences would stand on one position. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR15, §2023:13.18.38.3 SR15.
IDENTIFICATION DIVISION.
PROGRAM-ID. SROCCLIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 5 OCCURS 3 TIMES VALUE "*". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
