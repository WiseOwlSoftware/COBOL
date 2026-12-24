*>--- conformance-case
*> id: dyn_initialized
*> rules: [GR-13.18.38.4-18, GR-14.6.2.3.2-L2.6, GR-8.5.1.9.2-p3,
*>    GR-8.5.1.9.5-p1, 2014-GR-8.5.1.6.3.1-p3, 2014-GR-8.5.1.6.3.4-p1,
*>    2014-GR-14.6.2.1.2.1-L2.5]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
      *> OCCURS DYNAMIC INITIALIZED with a GROUP element (increment 3, data-model D9; ISO 8.5.1.9.5). Every occurrence
      *> -- those opened at FROM and any grown later -- is seeded with the one-occurrence element image (the group's
      *> VALUE clauses). A subscripted element read/write crosses the RefSending/RefReceiving accessor then the group
      *> field tail. FROM 3: occ 1 and 3 keep their seeded VALUEs; occ 2 is overwritten.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-INITIALIZED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ROW OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 3 INITIALIZED.
             10 WS-NAME PIC X(4) VALUE "----".
             10 WS-QTY  PIC 9(2) VALUE 7.
       01  WS-QTY-E1 PIC Z9.
       01  WS-QTY-E2 PIC Z9.
       01  WS-QTY-E3 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO WS-NAME OF WS-ROW (2).
           MOVE 99 TO WS-QTY OF WS-ROW (2).
           MOVE WS-QTY OF WS-ROW (1) TO WS-QTY-E1
           DISPLAY "R1=[" WS-NAME OF WS-ROW (1) "][" WS-QTY-E1 "]".
           MOVE WS-QTY OF WS-ROW (2) TO WS-QTY-E2
           DISPLAY "R2=[" WS-NAME OF WS-ROW (2) "][" WS-QTY-E2 "]".
           MOVE WS-QTY OF WS-ROW (3) TO WS-QTY-E3
           DISPLAY "R3=[" WS-NAME OF WS-ROW (3) "][" WS-QTY-E3 "]".
           STOP RUN.
