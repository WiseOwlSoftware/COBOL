      *>--- conformance-case
      *> id: select-when-below-level-01-ok
      *> rules: [2002-SR-13.16.49.2-1, 2014-SR-13.18.51.2-1,
      *>    SR-13.18.51.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of select-when-below-level-01:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWLV05-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SWLV05-C.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN F-IS-A.
           05  F-K PIC X.
               88  F-IS-A VALUE "A".
           05  F-G PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
