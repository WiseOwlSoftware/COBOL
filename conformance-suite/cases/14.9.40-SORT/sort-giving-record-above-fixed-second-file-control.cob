      *>--- conformance-case
      *> id: sort-giving-record-above-fixed-second-file-control
      *> rules: [2002-SR-14.8.36.2-11, 2014-SR-14.9.36.2-11,
      *>    SR-14.9.40.3-11, 1985-SR-XI.4.4.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of sort-giving-record-above-fixed-second-file: both
      *> GIVING files have records of 8 characters (§1985:XI.4.4.3
      *> SR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609SO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "M609SO.TMP".
           SELECT F1 ASSIGN TO "M609SO.IN".
           SELECT F2 ASSIGN TO "M609SO.OU2".
           SELECT F3 ASSIGN TO "M609SO.OU3".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD CONTAINS 8 CHARACTERS.
       01  SR.
           05 SK PIC 9(2).
           05 SX PIC X(6).
       FD  F1 RECORD CONTAINS 8 CHARACTERS.
       01  R1 PIC 9(8).
       FD  F2 RECORD CONTAINS 8 CHARACTERS.
       01  R2 PIC 9(8).
       FD  F3 RECORD CONTAINS 8 CHARACTERS.
       01  R3 PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE ZERO TO R1.
           WRITE R1.
           CLOSE F1.
           SORT SW ASCENDING KEY SK USING F1 GIVING F2 F3.
           DISPLAY "DONE".
           STOP RUN.
