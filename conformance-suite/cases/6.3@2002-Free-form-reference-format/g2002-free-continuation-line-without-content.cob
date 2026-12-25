*>--- conformance-case
*> id: g2002-free-continuation-line-without-content
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-free-continuation-line-without-content-control
*> source-format: free
*>---
*> §2002:6.3.1 p2 - "shall be specified on the continued line and on each continuation line": the
*> continuation line holds the quotation symbol and the closing delimiter alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRCNTNB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 0.
01 Y PIC X(4) VALUE "ABCD"-
    "". *> <<
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE X = 2
    IF X = 2 AND Y = "ABCD"
        DISPLAY "YES"
    END-IF
    STOP RUN.
