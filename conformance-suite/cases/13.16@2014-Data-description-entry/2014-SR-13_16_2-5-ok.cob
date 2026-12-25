      *>--- conformance-case
      *> id: 2014-SR-13_16_2-5-ok
      *> rules: [2002-SR-13.14.2-5, 2014-SR-13.16.2-5, SR-13.16.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_16_2-5:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5BAS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B IS EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
