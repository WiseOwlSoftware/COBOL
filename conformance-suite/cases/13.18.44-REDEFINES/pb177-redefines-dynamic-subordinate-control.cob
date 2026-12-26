*>--- conformance-case
*> id: pb177-redefines-dynamic-subordinate-control
*> rules: [SR-13.18.44.3-17, 2014-SR-13.18.44.2-17]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb177-redefines-dynamic-subordinate: the same program
*> with a table of fixed capacity.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2RDFC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(20).
01 B REDEFINES A.
   05 T PIC X(3) OCCURS 5.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
