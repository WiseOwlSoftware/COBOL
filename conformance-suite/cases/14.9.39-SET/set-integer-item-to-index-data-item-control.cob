*>--- conformance-case
*> id: set-integer-item-to-index-data-item-control
*> rules: [SR-14.9.39.3-4, 2014-SR-14.9.35.2-4, 2002-SR-14.8.35.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of set-integer-item-to-index-data-item: the sender is the
*> index-name, whose occurrence number, 3, K takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. SETKXE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
01 XE USAGE INDEX.
01 G.
   05 K PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    SET IX TO 3
    SET XE TO IX
    SET K TO IX
    DISPLAY G
    STOP RUN.
