      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-3-ok
      *> rules: [2002-SR-13.16.49.2-3, 2014-SR-13.18.51.2-3,
      *>    SR-13.18.51.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_51_2-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51S3-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D51S3-C.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
