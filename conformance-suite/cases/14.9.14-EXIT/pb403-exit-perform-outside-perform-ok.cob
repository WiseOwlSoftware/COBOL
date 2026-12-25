      *>--- conformance-case
      *> id: pb403-exit-perform-outside-perform-ok
      *> rules: [2002-SR-14.8.13.2-10, 2014-SR-14.9.13.2-10,
      *>    SR-14.9.14.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb403-exit-perform-outside-perform:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB403NEG1-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 1 TIMES
           DISPLAY "A"
           EXIT PERFORM
           END-PERFORM.
           DISPLAY "B".
           STOP RUN.
