      *>--- conformance-case
      *> id: l1-present-when-level-01-ok
      *> rules: [2002-SR-13.14.2-18, 2014-SR-13.16.2-20, SR-13.16.3-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1-present-when-level-01:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PW01-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
       01 WS-A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
