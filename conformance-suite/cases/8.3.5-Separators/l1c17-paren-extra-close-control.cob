      *>--- conformance-case
      *> id: l1c17-paren-extra-close-control
      *> rules: [SR-8.3.5-4, 2014-SR-8.3.2-4, 2014-SR-8.8.1.1-5,
      *>    2002-SR-8.8.1.1-5, GR-8.8.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c17-paren-extra-close:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17H2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-A PIC 999.
       01 N-B PIC 999 VALUE 4.
       01 W-S PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N-A = (N-B + 1).
           DISPLAY "OK"
           STOP RUN.
