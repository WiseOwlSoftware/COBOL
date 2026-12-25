      *>--- conformance-case
      *> id: 2002-SR-13_16_27_2-2-ok
      *> rules: [2002-SR-13.16.27.2-2, 2014-SR-13.18.29.2-2,
      *>    SR-13.18.29.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_27_2-2: B2 is of usage bit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
           05 B1 PIC 1 USAGE BIT.
           05 B2 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
