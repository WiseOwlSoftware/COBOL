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
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSLVL2-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           RAISE EXCEPTION EC-USER-SUITE.
           DISPLAY "DONE".
           STOP RUN.
