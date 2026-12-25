*>--- conformance-case
*> id: g2002-free-literal-without-continuation-indicator-control
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of g2002-free-literal-without-continuation-indicator:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRCNTUBK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Y PIC X(4) VALUE "AB"-
    "CD".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY Y
    STOP RUN.
