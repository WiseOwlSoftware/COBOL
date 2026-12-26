      *>--- conformance-case
      *> id: merge-using-varying-range-starts-below-control
      *> rules: [2002-SR-14.8.23.2-3, 2014-SR-14.9.23.2-3,
      *>    SR-14.9.24.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of merge-using-varying-range-starts-below: the
      *> second USING file has records of 4 to 6 characters, as the
      *> merge file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGVRBC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGVRBC.TMP".
           SELECT F1 ASSIGN TO "MRGVRBC.IN1".
           SELECT F2 ASSIGN TO "MRGVRBC.IN2".
           SELECT FG ASSIGN TO "MRGVRBC.OUT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
       01  SR.
           05 SK PIC 99.
           05 SV PIC X(4).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2
           RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
       01  R2-S PIC X(4).
       01  R2-L PIC X(6).
       FD  FG.
       01  RG PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
