*>--- conformance-case
*> id: pb1467-variable-length-group-incompatible-relation-control
*> rules: [GR-8.5.1.12.1-p1, 2014-GR-8.5.1.9-p2, SR-8.5.1.12.1-p2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.5.1.12.1 p2: a variable-length group is compared only with a compatible group. G1 and G2
*> have each a dynamic-length item at relative byte position 2 and hold the same values, so they are
*> equal. The control of pb1467-variable-length-group-incompatible-relation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1467-VLG-BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1A PIC X(2) VALUE "AB".
          05 G1D PIC X DYNAMIC LENGTH.
       01 X1 PIC X(5).
       01 G2.
          05 G2A PIC X(2) VALUE "AB".
          05 G2D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "CDE" TO X1 G1D G2D
           IF G1 = G2
              DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
