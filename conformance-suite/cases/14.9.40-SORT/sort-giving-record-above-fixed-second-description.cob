      *>--- conformance-case
      *> id: sort-giving-record-above-fixed-second-description
      *> rules: [2002-SR-14.8.36.2-11, 2014-SR-14.9.36.2-11,
      *>    SR-14.9.40.3-11, 1985-SR-XI.4.4.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control:
      *>    sort-giving-record-above-fixed-second-description-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.3 SR10: "the size of the records contained in the
      *> file referenced by file-name-1 must not be larger than the
      *> largest record described for the file referenced by
      *> file-name-3." (§2023:14.9.40.3 SR11, §2014:14.9.36.2 SR11,
      *> §2002:14.8.36.2 SR11 the same.) No file has a RECORD clause.
      *> The records of the GIVING file have 6 characters; the sort file
      *> has two record descriptions, the first of 6 and the second of
      *> 8. A compiler that takes the first one for the size of the sort
      *> file's records accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609SL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "M609SL.TMP".
           SELECT F1 ASSIGN TO "M609SL.IN".
           SELECT F2 ASSIGN TO "M609SL.OUT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(2).
           05 SX PIC X(4).
       01  SR-L PIC X(8).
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
<<         SORT SW ASCENDING KEY SK USING F1 GIVING F2.
           DISPLAY "DONE".
           STOP RUN.
