      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1-5-control
      *> rules: [2002-SR-8.3.1.1-5, 2014-SR-8.3.1.1-5, SR-8.3.2.1-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the four 2014-SR-8_3_1_1-5 flagged tests: the
      *> data-name is the intrinsic-function-name REVERSE, which
      *> §2002:8.3.1.1 SR5 permits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5-REVERSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 REVERSE PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
