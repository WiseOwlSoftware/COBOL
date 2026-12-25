*>--- conformance-case
*> id: pb118-substitute-tail-class-control
*> rules: [AR-15.87.3-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb118-substitute-tail-class: the same program with a
*> second pair of class alphanumeric. A becomes Z and B becomes Y.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB118SC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ABC".
01 R PIC X(10).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION SUBSTITUTE(X3 "A" "Z" "B" "Y") TO R
    DISPLAY R
    STOP RUN.
