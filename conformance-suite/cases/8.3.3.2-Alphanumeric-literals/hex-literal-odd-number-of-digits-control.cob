      *>--- conformance-case
      *> id: hex-literal-odd-number-of-digits-control
      *> rules: [2002-SR-8.3.1.2.1.2-6, 2014-SR-8.3.1.2.1.2-6,
      *>    SR-8.3.3.2.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> hex-literal-odd-number-of-digits:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXODD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
           MOVE X"4141" TO W
           DISPLAY "OK"
           STOP RUN.
