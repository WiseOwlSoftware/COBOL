      *>--- conformance-case
      *> id: display-of-a-numeric-edited-item-of-usage-display-ok
      *> rules: [GR-8.5.2.1-T2.6, 2014-GR-8.5.2-T3.5,
      *>    2002-GR-8.5.2-T3.5, AR-15.26.3-1, 2014-AR-15.23.2-1,
      *>    2002-AR-15.21.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of display-of-a-numeric-edited-item-of-usage-display:
      *> E is of usage national, so it is of class national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEDISPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9 USAGE NATIONAL.
       01  R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO E
             MOVE FUNCTION DISPLAY-OF (E) TO R
           DISPLAY "OK"
           STOP RUN.
