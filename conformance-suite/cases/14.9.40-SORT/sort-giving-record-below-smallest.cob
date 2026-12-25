      *>--- conformance-case
      *> id: sort-giving-record-below-smallest
      *> rules: [2002-SR-14.8.36.2-11, 2014-SR-14.9.36.2-11,
      *>    SR-14.9.40.3-11, 1985-SR-XI.4.4.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sort-giving-record-below-smallest-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR11. The marked SORT statement breaks it: the
      *> sort file has records smaller than the smallest of the GIVING
      *> file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTG1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SRTG1.TMP".
           SELECT F1 ASSIGN TO "SRTG1.IN".
           SELECT F2 ASSIGN TO "SRTG1.OUT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01  SR.
           05 SK PIC 9(2).
           05 SX PIC X(4).
       FD  F1.
       01  R1 PIC 9(6).
       FD  F2
           RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
       01  R2 PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE ZERO TO R1
           WRITE R1
           CLOSE F1
<<         SORT SW ASCENDING KEY SK USING F1 GIVING F2
           DISPLAY "DONE"
           STOP RUN.
