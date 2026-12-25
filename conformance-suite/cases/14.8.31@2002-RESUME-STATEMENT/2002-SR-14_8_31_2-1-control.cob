      *>--- conformance-case
      *> id: 2002-SR-14_8_31_2-1-control
      *> rules: [2002-SR-14.8.31.2-1, 2014-SR-14.9.31.2-1,
      *>    SR-14.9.33.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-14_8_31_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESTEST-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           DISPLAY "M".
           STOP RUN.
