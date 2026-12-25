      *>--- conformance-case
      *> id: select-when-format-variable-not-first-ok
      *> rules: [2002-SR-13.16.49.2-5, 2014-SR-13.18.51.2-5,
      *>    SR-13.18.51.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of select-when-format-variable-not-first:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWFMT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SWFMT-C.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F FORMAT CHARACTER DATA
           RECORD IS VARYING FROM 1 TO 5 CHARACTERS.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-TXT PIC X.
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
           05  F-B-TXT PIC X.
           05  F-B-MORE PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
