      *>--- conformance-case
      *> id: select-when-conditional-variable-position-ok
      *> rules: [2002-SR-13.16.49.2-4, 2014-SR-13.18.51.2-4,
      *>    SR-13.18.51.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of select-when-conditional-variable-position:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWPOS-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SWPOS-C.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-TXT PIC X(3).
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
           05  F-B-TXT PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
