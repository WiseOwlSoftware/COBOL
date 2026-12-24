      *>--- conformance-case
      *> id: 2014-SR-13_10_2-12-ok
      *> rules: [2014-SR-13.10.2-12, SR-13.10.3-12]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_10_2-12:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       01 K CONSTANT AS LENGTH OF W.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
