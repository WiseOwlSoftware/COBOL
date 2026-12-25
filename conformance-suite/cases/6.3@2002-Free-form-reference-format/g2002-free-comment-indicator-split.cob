*>--- conformance-case
*> id: g2002-free-comment-indicator-split
*> rules: [2002-SR-6.3.1-p3, 2014-SR-6.4.1-p3, SR-6.4.2-p3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-free-comment-indicator-split-control
*> source-format: free
*>---
*> §2002:6.3.1 p3 - "All characters composing any multiple-character separator or multiple-character
*> indicator shall be specified on the same line": the floating comment indicator is divided between
*> two lines.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRSPLCB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 0.
01 Y PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE X = 2 *
> COMMENT *> <<
    IF X = 2 AND Y = "ABCD"
        DISPLAY "YES"
    END-IF
    STOP RUN.
