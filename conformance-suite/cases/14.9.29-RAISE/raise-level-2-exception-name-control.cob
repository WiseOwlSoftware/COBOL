      *>--- conformance-case
      *> id: raise-level-2-exception-name-control
      *> rules: [2014-SR-14.9.28.2-1, 2002-SR-14.8.28.2-1,
      *>    SR-14.9.29.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> raise-level-2-exception-name:
      *> the same program with the violation removed.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSLVL2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N = 1
               RAISE EXCEPTION EC-SIZE-OVERFLOW
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
