*>--- conformance-case
*> id: scr-sr-occurs-second-dimension-differs
*> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-second-dimension-differs-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.36.2 SR12: "that screen description entry shall be part of a table with the same number of dimensions
*> and number of occurrences in each dimension as the identifier representing the receiving or sending operand" A
*> refusal: the screen item lies in a table of 2 by 3 occurrences and its FROM clause names an element of a table of 2
*> by 4: the dimensions and the first number agree, the second number differs. Nothing else in the program is wrong. A
*> compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR13, §2023:13.18.38.3 SR13.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX065.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-R OCCURS 2 TIMES.
        10  WS-E PIC X(3) OCCURS 4 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 2 TIMES.
        10  LINE PLUS 1 COLUMN PLUS 1 PIC X(3) OCCURS 3 TIMES FROM WS-E. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
