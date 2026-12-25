      *>--- conformance-case
      *> id: pb1139-merge-file-repeated-control
      *> rules: [SR-14.9.24.3-7, 2014-SR-14.9.23.2-7,
      *>    2002-SR-14.8.23.2-7, 1985-SR-XI.4.1.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb1139-merge-file-repeated:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139E-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139E.tmp".
           SELECT SW2 ASSIGN TO "PB1139Es2.tmp".
           SELECT F1 ASSIGN TO "PB1139E1.dat".
           SELECT F2 ASSIGN TO "PB1139E2.dat".
           SELECT F3 ASSIGN TO "PB1139E3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9(4).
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
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2
           CLOSE F1 F2
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3
           DISPLAY "OK"
           STOP RUN.
