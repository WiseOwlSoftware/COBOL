      *>--- conformance-case
      *> id: raise-level-2-exception-name
      *> rules: [2014-SR-14.9.28.2-1, 2002-SR-14.8.28.2-1,
      *>    SR-14.9.29.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: raise-level-2-exception-name-control
      *>---
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSLVL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N = 1
<<             RAISE EXCEPTION EC-SIZE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
