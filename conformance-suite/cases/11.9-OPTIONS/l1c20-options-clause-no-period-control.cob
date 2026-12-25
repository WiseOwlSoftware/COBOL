      *>--- conformance-case
      *> id: l1c20-options-clause-no-period-control
      *> rules: [SR-11.9.3-1, 2014-SR-11.9.2-1, 2002-SR-11.8.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c20-options-clause-no-period:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20BK.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN.
