      *>--- conformance-case
      *> id: rollback-in-sort-output-procedure
      *> rules: [SR-14.9.36.3-2]
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: rollback-in-sort-output-procedure-control
      *>---
      *> The leg of §2023:14.9.36.3 SR2: the output procedure of a SORT
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RBOUT.srt".
           SELECT F1 ASSIGN TO "RBOUT1.dat".
           SELECT F2 ASSIGN TO "RBOUT2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       E1.
           CONTINUE.
       DRAIN SECTION.
       D1.
<<         ROLLBACK.
