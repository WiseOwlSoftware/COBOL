      *>--- conformance-case
      *> id: sort-giving-sort-merge-file-second
      *> rules: [SR-14.9.40.3-8, 2014-SR-14.9.36.2-8,
      *>    2002-SR-14.8.36.2-8, 1985-SR-XI.4.4.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sort-using-sort-merge-file-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR8 (§2014:14.9.36.2 SR8, §2002:14.8.36.2 SR8,
      *> §1985:XI.4.4.3 SR6). The first file of the GIVING phrase has a
      *> file description entry; the second, S2, is a sort-merge file.
      *> Fails if only the first file of the phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSD2G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S2 ASSIGN TO "SRTSD.TM2".
           SELECT SW ASSIGN TO "SRTSD.TMP".
           SELECT F1 ASSIGN TO "SRTSD.IN".
           SELECT F2 ASSIGN TO "SRTSD.OUT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       SD  S2.
       01  S2-REC PIC 9(4).
       FD  F1.
       01  R1 PIC 9(4).
       FD  F2.
       01  R2 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE 1234 TO R1
           WRITE R1
           CLOSE F1
<<         SORT SW ASCENDING KEY SK USING F1 GIVING F2 S2
           DISPLAY "DONE"
           STOP RUN.
