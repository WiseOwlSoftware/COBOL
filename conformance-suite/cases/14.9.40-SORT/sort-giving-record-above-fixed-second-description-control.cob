      *>--- conformance-case
      *> id: sort-giving-record-above-fixed-second-description-control
      *> rules: [2002-SR-14.8.36.2-11, 2014-SR-14.9.36.2-11,
      *>    SR-14.9.40.3-11, 1985-SR-XI.4.4.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> sort-giving-record-above-fixed-second-description: the second
      *> record description has 6 characters too (§1985:XI.4.4.3 SR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609SM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "M609SM.TMP".
           SELECT F1 ASSIGN TO "M609SM.IN".
           SELECT F2 ASSIGN TO "M609SM.OUT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(2).
           05 SX PIC X(4).
       01  SR-L PIC X(6).
       FD  F1.
       01  R1 PIC 9(6).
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
