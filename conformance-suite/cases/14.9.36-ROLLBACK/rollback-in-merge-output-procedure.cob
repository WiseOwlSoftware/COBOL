      *>--- conformance-case
      *> id: rollback-in-merge-output-procedure
      *> rules: [SR-14.9.36.3-2]
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: rollback-in-merge-output-procedure-control
      *>---
      *> The leg of §2023:14.9.36.3 SR2: the output procedure of a
      *> MERGE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBMRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RBMRG.srt".
           SELECT F1 ASSIGN TO "RBMRG1.dat".
           SELECT F2 ASSIGN TO "RBMRG2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
           05 SV PIC XX.
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       E1.
           CONTINUE.
       DRAIN SECTION.
       D1.
<<         ROLLBACK.
