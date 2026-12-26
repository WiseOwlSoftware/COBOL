      *>--- conformance-case
      *> id: merge-using-later-larger-description
      *> rules: [1985-SR-XI.4.1.3-3, 2002-SR-14.8.23.2-3,
      *>    2014-SR-14.9.23.2-3, SR-14.9.24.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: merge-using-later-larger-description-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR3 (§2002:14.8.23.2 SR3, §2014:14.9.23.2 SR3,
      *> §2023:14.9.24.3 SR3): where the merge file has fixed length
      *> records, the records of file-name-2 "must not be greater than
      *> the largest record described for file-name-1". The merge file
      *> has records of 6 characters; the first record description of
      *> F1 has 4, the second 8. Fails if only the first record
      *> description of a USING file is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGULF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGULF.TMP".
           SELECT F1 ASSIGN TO "MRGULF1.DAT".
           SELECT F2 ASSIGN TO "MRGULF2.DAT".
           SELECT FG ASSIGN TO "MRGULFG.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC 9(2).
           05  SX PIC X(4).
       FD  F1.
       01  R1-A PIC X(4).
       01  R1-B PIC X(8).
       FD  F2.
       01  R2 PIC X(6).
       FD  FG.
       01  RG PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
