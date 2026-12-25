      *>--- conformance-case
      *> id: sort-giving-record-above-fixed-second-file
      *> rules: [2002-SR-14.8.36.2-11, 2014-SR-14.9.36.2-11,
      *>    SR-14.9.40.3-11, 1985-SR-XI.4.4.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sort-giving-record-above-fixed-second-file-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.3 SR10: "the size of the records contained in the
      *> file referenced by file-name-1 must not be larger than the
      *> largest record described for the file referenced by
      *> file-name-3." (§2023:14.9.40.3 SR11, §2014:14.9.36.2 SR11,
      *> §2002:14.8.36.2 SR11 the same.) The sort file has records of 8
      *> characters; the first GIVING file has 8 as well, the second has
      *> fixed length records of 6. A compiler that checks the first
      *> GIVING file alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609SN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "M609SN.TMP".
           SELECT F1 ASSIGN TO "M609SN.IN".
           SELECT F2 ASSIGN TO "M609SN.OU2".
           SELECT F3 ASSIGN TO "M609SN.OU3".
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
       FD  F3 RECORD CONTAINS 6 CHARACTERS.
       01  R3 PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE ZERO TO R1.
           WRITE R1.
           CLOSE F1.
<<         SORT SW ASCENDING KEY SK USING F1 GIVING F2 F3.
           DISPLAY "DONE".
           STOP RUN.
