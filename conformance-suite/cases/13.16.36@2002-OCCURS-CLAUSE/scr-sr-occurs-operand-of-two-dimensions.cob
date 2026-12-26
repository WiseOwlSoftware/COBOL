*>--- conformance-case
*> id: scr-sr-occurs-operand-of-two-dimensions
*> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-occurs-operand-of-two-dimensions-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.36.2 SR12: "that screen description entry shall be part of a table with the same number of dimensions
*> and number of occurrences in each dimension as the identifier representing the receiving or sending operand" A
*> refusal: the entry occurs 3 times, in one dimension, and its FROM clause names an element of a table of two
*> dimensions of 3 occurrences each. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.38.2 SR13, §2023:13.18.38.3 SR13.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX043.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-R OCCURS 3 TIMES.
        10  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 PIC X(3) OCCURS 3 TIMES FROM WS-E. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
