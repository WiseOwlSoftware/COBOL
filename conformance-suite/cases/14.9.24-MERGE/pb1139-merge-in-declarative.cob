      *>--- conformance-case
      *> id: pb1139-merge-in-declarative
      *> rules: [SR-14.9.24.3-1, 2014-SR-14.9.23.2-1,
      *>    1985-SR-XI.4.1.3-1, 2002-SR-14.8.23.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1139-merge-in-declarative-control
      *>---
      *> The leg of §1985:XI.4.1.3 SR1, §2002:14.8.23.2 SR1,
      *> §2014:14.9.23.2 SR1, §2023:14.9.24.3 SR1: a MERGE statement in
      *> a declarative procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139B.tmp".
           SELECT SW2 ASSIGN TO "PB1139Bs2.tmp".
           SELECT F1 ASSIGN TO "PB1139B1.dat".
           SELECT F2 ASSIGN TO "PB1139B2.dat".
           SELECT F3 ASSIGN TO "PB1139B3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3.
       D1P.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "DONE".
           STOP RUN.
