*>--- conformance-case
*> id: obsolete-2002-communication-control
*> rules: [2002-GR-A-p2, 2002-GR-8.3.1.1.1-p2, 2002-SR-8.4.5-p7]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> The control of obsolete-2002-communication: the program
*> without the obsolete element, which has the place marked.
IDENTIFICATION DIVISION.
PROGRAM-ID. OBSELEM.
DATA DIVISION.
WORKING-STORAGE SECTION.   *> <<
01  CIN-REC PIC X(87).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
