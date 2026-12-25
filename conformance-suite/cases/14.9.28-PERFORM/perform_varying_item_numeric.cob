      *>--- conformance-case
      *> id: perform_varying_item_numeric
      *> rules: [2002-SR-14.8.27.2-2, 2014-SR-14.9.27.2-2,
      *>    SR-14.9.28.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of perform-varying-item-not-numeric: P is
      *> numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFNNUMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 9.
       01 C PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING P FROM 1 BY 1 UNTIL C = "Y"
               MOVE "Y" TO C
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
