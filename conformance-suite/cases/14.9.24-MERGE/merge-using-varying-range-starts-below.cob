      *>--- conformance-case
      *> id: merge-using-varying-range-starts-below
      *> rules: [2002-SR-14.8.23.2-3, 2014-SR-14.9.23.2-3,
      *>    SR-14.9.24.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    merge-using-varying-range-starts-below-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR3 (§2014:14.9.23.2 SR3, §2002:14.8.23.2
      *> SR3): "If the file description entry for file-name-1
      *> describes variable-length records, the file description
      *> entry for file-name-2 or file-name-3 shall describe neither
      *> records smaller than the smallest record nor larger than the
      *> largest record described for file-name-1."
      *> The merge file has records of 4 to 6 characters, the second
      *> USING file records of 3 to 6. Its largest record is within
      *> the range and its smallest is below it. A compiler that
      *> compares only the largest record of the USING file with the
      *> two bounds accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGVRB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGVRB.TMP".
           SELECT F1 ASSIGN TO "MRGVRB.IN1".
           SELECT F2 ASSIGN TO "MRGVRB.IN2".
           SELECT FG ASSIGN TO "MRGVRB.OUT".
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
           RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01  R2-S PIC X(3).
       01  R2-L PIC X(6).
       FD  FG.
       01  RG PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
