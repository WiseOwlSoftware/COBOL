      *>--- conformance-case
      *> id: sort-in-merge-output-procedure
      *> rules: [SR-14.9.40.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: sort-in-merge-output-procedure-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR3: a SORT statement of format 1 shall not
      *> appear "in an input or output procedure". PR is the output
      *> procedure of a MERGE statement. Fails if only the procedures of
      *> SORT statements are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRINMG.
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
           DISPLAY "DONE".
           STOP RUN.
       PR SECTION.
       P1.
<<         SORT SW ASCENDING KEY SK USING F1 GIVING FG.
