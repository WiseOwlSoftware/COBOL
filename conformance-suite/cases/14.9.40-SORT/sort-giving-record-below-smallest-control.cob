      *>--- conformance-case
      *> id: sort-giving-record-below-smallest-control
      *> rules: [2002-SR-14.8.36.2-11, 2014-SR-14.9.36.2-11,
      *>    SR-14.9.40.3-11, 1985-SR-XI.4.4.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of sort-giving-record-below-smallest: no record of
      *> file-name-1 is smaller than the smallest of file-name-3.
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
           RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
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
           SORT SW ASCENDING KEY SK USING F1 GIVING F2
           DISPLAY "DONE"
           STOP RUN.
