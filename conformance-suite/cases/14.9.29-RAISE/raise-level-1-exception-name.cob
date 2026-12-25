      *>--- conformance-case
      *> id: raise-level-1-exception-name
      *> rules: [2014-SR-14.9.28.2-1, 2002-SR-14.8.28.2-1,
      *>    SR-14.9.29.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: raise-level-2-exception-name-control
      *>---
      *> §2002:14.8.28.2 SR1 (§2014:14.9.28.2 SR1, §2023:14.9.29.3 SR1):
      *> "Exception-name-1 shall be a level-3 exception-name". EC-ALL is
      *> the level-1 exception-name. Fails if only the level-2 names are
      *> refused.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSLVL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N = 1
<<             RAISE EXCEPTION EC-ALL
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
