*>--- conformance-case
*> id: pb249-trim-arg2-class-control
*> rules: [AR-15.96.3-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb249-trim-arg2-class: the same program with a second
*> argument-2 of class alphanumeric. The leading A and the trailing C are
*> removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRIMARG2CC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ABC".
01 R PIC X(10).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TRIM(X3 "A" "C") TO R
    DISPLAY R
    STOP RUN.
