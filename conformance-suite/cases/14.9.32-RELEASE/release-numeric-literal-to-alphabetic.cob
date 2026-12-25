      *>--- conformance-case
      *> id: release-numeric-literal-to-alphabetic
      *> rules: [2002-SR-14.8.30.2-3, 2014-SR-14.9.30.2-3,
      *>    SR-14.9.32.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: release-numeric-literal-to-alphabetic-control
      *>---
      *> The leg of §2002:14.8.30.2 SR3, §2014:14.9.30.2 SR3,
      *> §2023:14.9.32.3 SR3: literal-1: a numeric literal is no valid
      *> sender to an alphabetic record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLLIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLLIT.srt".
           SELECT F1 ASSIGN TO "RLLIT1.dat".
           SELECT F2 ASSIGN TO "RLLIT2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC A(4).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       E1.
<<         RELEASE SR FROM 5.
       DRAIN SECTION.
       D1.
           CONTINUE.
