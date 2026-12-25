      *>--- conformance-case
      *> id: pb7870-select-when-display-national-ok
      *> rules: [2002-SR-13.16.49.2-4, 2014-SR-13.18.51.2-4,
      *>    SR-13.18.51.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of pb7870-select-when-display-national:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870H-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7870H-C.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN IS-A.
           05  A-K PIC X.
                   88  IS-A VALUE "A".
           05  A-REST PIC X(8).
       01  F-B SELECT WHEN IS-B.
           05  B-K PIC X.
                   88  IS-B VALUE "B".
           05  B-REST PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
