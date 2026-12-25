      *>--- conformance-case
      *> id: 2014-SR-8_8_1_1-5-control
      *> rules: [2014-SR-8.8.1.1-5, 2002-SR-8.8.1.1-5,
      *>    1985-SR-VI.6.2.3-4]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_1_1-5:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T5BT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = + A.
           DISPLAY "OK"
           STOP RUN.
