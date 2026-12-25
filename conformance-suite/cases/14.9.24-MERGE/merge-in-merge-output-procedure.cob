      *>--- conformance-case
      *> id: merge-in-merge-output-procedure
      *> rules: [SR-14.9.24.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: merge-in-merge-output-procedure-control
      *>---
      *> The leg of §2023:14.9.24.3 SR1: the output procedure of
      *> another MERGE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGINMG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MGINMG.srt".
           SELECT SX ASSIGN TO "MGINMGx.srt".
           SELECT F1 ASSIGN TO "MGINMG1.dat".
           SELECT F2 ASSIGN TO "MGINMG2.dat".
           SELECT FG ASSIGN TO "MGINMGg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       SD  SX.
       01  XR.
           05 XK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  FG.
       01  RG PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SX ASCENDING KEY XK USING F1 F2
               OUTPUT PROCEDURE IS PR.
           DISPLAY "DONE".
           STOP RUN.
       PR SECTION.
       P1.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
