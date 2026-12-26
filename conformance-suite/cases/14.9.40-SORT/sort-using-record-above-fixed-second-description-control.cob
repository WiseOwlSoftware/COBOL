      *>--- conformance-case
      *> id: sort-using-record-above-fixed-second-description-control
      *> rules: [2002-SR-14.8.36.2-5, 2014-SR-14.9.36.2-5,
      *>    SR-14.9.40.3-5, 1985-SR-XI.4.4.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> sort-using-record-above-fixed-second-description:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7SRTULC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P7SRTULC.TMP".
           SELECT F1 ASSIGN TO "P7SRTULC.IN".
           SELECT F2 ASSIGN TO "P7SRTULC.OUT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(2).
           05 SX PIC X(4).
       FD  F1.
       01  R1 PIC 9(6).
       01  R1-L PIC X(6).
       FD  F2.
       01  R2 PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE ZERO TO R1.
           WRITE R1.
           CLOSE F1.
           SORT SW ASCENDING KEY SK USING F1 GIVING F2.
           DISPLAY "DONE".
           STOP RUN.
