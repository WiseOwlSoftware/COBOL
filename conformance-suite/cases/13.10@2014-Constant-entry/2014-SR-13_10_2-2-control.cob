      *>--- conformance-case
      *> id: 2014-SR-13_10_2-2-control
      *> rules: [2014-SR-13.10.2-2, SR-13.10.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_10_2-2: the same program without the
      *> violation. The directive has the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDIRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 1.
<<     >>IF 1 = 1
       01 Z PIC X.
       >>END-IF
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
