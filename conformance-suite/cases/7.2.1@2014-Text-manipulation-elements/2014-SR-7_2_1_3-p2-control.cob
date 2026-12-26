      *>--- conformance-case
      *> id: 2014-SR-7_2_1_3-p2-control
      *> rules: [2014-SR-7.2.1.3-p2, 1985-SR-III.2-p230,
      *>    2002-SR-7.1.1.3-p2, SR-7.2.2.4-p2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-7_2_1_3-p2: the same program with the
      *> two equal signs of the opening delimiter side by side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTSPCC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZ== BY ==DISPLAY==.
           DISPLAY "OK".
           STOP RUN.
