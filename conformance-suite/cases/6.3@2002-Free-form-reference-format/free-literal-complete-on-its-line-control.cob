*>--- conformance-case
*> id: free-literal-complete-on-its-line-control
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of free-literal-without-continuation-indicator: the
*> literal is complete on its line.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRNOINDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-A PIC X(12) VALUE
    "ABCDEF" *> <<
    .
PROCEDURE DIVISION.
    DISPLAY W-A.
    STOP RUN.
