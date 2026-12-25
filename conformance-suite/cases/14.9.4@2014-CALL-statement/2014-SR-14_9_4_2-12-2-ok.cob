      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-12-2-ok
      *> rules: [2014-SR-14.9.4.2-12, SR-14.9.4.3-12]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_4_2-12-2: the table of the group
      *> has a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12CM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 D PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO D (1)
           MOVE "B" TO D (2)
           MOVE "C" TO D (3)
           CALL "S12CX" USING G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12CX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED WITH " L
           GOBACK.
       END PROGRAM S12CX.
       END PROGRAM S12CM.
