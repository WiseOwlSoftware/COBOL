      *>--- conformance-case
      *> id: merge-giving-one-file-twice-85-control
      *> rules: [1985-SR-XI.4.1.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-giving-one-file-twice-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGG85C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGG85CS.TMP".
           SELECT F1 ASSIGN TO "MRGGG85C1.DAT".
           SELECT F2 ASSIGN TO "MRGGG85C2.DAT".
           SELECT G1 ASSIGN TO "MRGGG85C3.DAT".
           SELECT G2 ASSIGN TO "MRGGG85C4.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  G1.
       01  T1 PIC X(4).
       FD  G2.
       01  T2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK
               USING F1 F2 GIVING G1 G2.
           DISPLAY "DONE".
           STOP RUN.
