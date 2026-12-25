      *>--- conformance-case
      *> id: merge-giving-below-a-later-larger-record-85
      *> rules: [1985-SR-XI.4.1.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-giving-below-a-later-larger-record-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR11: when the GIVING file has fixed length
      *> records, "the size of the records contained in the file
      *> referenced by file-name-1 must not be greater than the largest
      *> record described for file-name-4." The merge file describes
      *> records of 4 and then of 8 characters; the GIVING file has
      *> records of 6. A compiler that compares the first record
      *> description of the merge file only accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21GF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "M21GF.TMP".
           SELECT F1 ASSIGN TO "M21GF1.DAT".
           SELECT F2 ASSIGN TO "M21GF2.DAT".
           SELECT FG ASSIGN TO "M21GFG.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR-A.
           05  SK PIC 99.
           05  SV PIC X(2).
       01  SR-B PIC X(8).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       FD  FG
           RECORD CONTAINS 6 CHARACTERS.
       01  RG PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
