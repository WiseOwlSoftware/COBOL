*>--- conformance-case
*> id: g2002-free-continued-line-with-content
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:6.3.1 p2: the continued line and the continuation line each
*> hold characters of the literal, which is ABCD. The control of
*> g2002-free-continued-line-without-content.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRCNTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Y PIC X(4) VALUE "AB"-
    "CD".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY Y
    STOP RUN.
