*>--- conformance-case
*> id: g2002-free-continuation-without-quotation-symbol-control
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of g2002-free-continuation-without-quotation-symbol:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRCNTWBK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 0.
01 Y PIC X(4) VALUE "AB"-
    "CD".
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE X = 2
    IF X = 2 AND Y = "ABCD"
        DISPLAY "YES"
    END-IF
    STOP RUN.
