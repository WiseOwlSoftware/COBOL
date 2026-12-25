      *>--- conformance-case
      *> id: pb1139-merge-in-declarative-control
      *> rules: [SR-14.9.24.3-1, 2014-SR-14.9.23.2-1,
      *>    1985-SR-XI.4.1.3-1, 2002-SR-14.8.23.2-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb1139-merge-in-declarative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139B-C.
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
           DISPLAY "D".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "DONE".
           STOP RUN.
