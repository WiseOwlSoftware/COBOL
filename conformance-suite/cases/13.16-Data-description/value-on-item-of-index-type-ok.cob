*>--- conformance-case
*> id: value-on-item-of-index-type-ok
*> rules: [SR-13.16.3-10, 2002-SR-13.14.2-10, 2014-SR-13.16.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of value-on-item-of-index-type: the same item without the VALUE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALTYPC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TI TYPEDEF USAGE INDEX.
01 V TYPE TI.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
