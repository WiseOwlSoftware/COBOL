      *>--- conformance-case
      *> id: merge-using-later-larger-description-control
      *> rules: [1985-SR-XI.4.1.3-3, 2002-SR-14.8.23.2-3,
      *>    2014-SR-14.9.23.2-3, SR-14.9.24.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of merge-using-later-larger-description: the second
      *> record description of F1 has 6 characters, as the records of
      *> the merge file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGULC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGULC.TMP".
           SELECT F1 ASSIGN TO "MRGULC1.DAT".
           SELECT F2 ASSIGN TO "MRGULC2.DAT".
           SELECT FG ASSIGN TO "MRGULCG.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC 9(2).
           05  SX PIC X(4).
       FD  F1.
       01  R1-A PIC X(4).
       01  R1-B PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       FD  FG.
       01  RG PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
