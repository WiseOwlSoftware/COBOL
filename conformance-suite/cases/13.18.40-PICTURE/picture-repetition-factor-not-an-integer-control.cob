      *>--- conformance-case
      *> id: picture-repetition-factor-not-an-integer-control
      *> rules: [2014-SR-13.18.40.2-6, SR-13.18.40.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of picture-repetition-factor-not-an-integer: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICREPNIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K15 CONSTANT AS 1.5.
       01  K2 CONSTANT AS 2.
       01  A PIC X(K2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
