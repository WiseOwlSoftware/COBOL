*>--- conformance-case
*> id: g2002-free-comment-indicator-split-control
*> rules: [2002-SR-6.3.1-p3, 2014-SR-6.4.1-p3, SR-6.4.2-p3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of g2002-free-comment-indicator-split:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRSPLCBK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 0.
01 Y PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE X = 2 *> COMMENT
    IF X = 2 AND Y = "ABCD"
        DISPLAY "YES"
    END-IF
    STOP RUN.
