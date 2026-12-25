      *>--- conformance-case
      *> id: sort-in-merge-output-procedure-control
      *> rules: [SR-14.9.40.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Control of sort-in-merge-output-procedure: the SORT statement
      *> stands after the MERGE statement and not in its output
      *> procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRINMGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SRINMG.srt".
           SELECT SX ASSIGN TO "SRINMGx.srt".
           SELECT F1 ASSIGN TO "SRINMG1.dat".
           SELECT F2 ASSIGN TO "SRINMG2.dat".
           SELECT FG ASSIGN TO "SRINMGg.dat".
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
           SORT SW ASCENDING KEY SK USING F1 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
       PR SECTION.
       P1.
           CONTINUE.
