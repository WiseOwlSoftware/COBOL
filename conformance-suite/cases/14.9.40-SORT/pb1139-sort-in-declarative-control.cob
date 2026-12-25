      *>--- conformance-case
      *> id: pb1139-sort-in-declarative-control
      *> rules: [SR-14.9.40.3-3, 2014-SR-14.9.36.2-1,
      *>    2002-SR-14.8.36.2-1, 1985-SR-XI.4.4.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb1139-sort-in-declarative: the SORT statement
      *> stands outside the declaratives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139A.tmp".
           SELECT SW2 ASSIGN TO "PB1139As2.tmp".
           SELECT F1 ASSIGN TO "PB1139A1.dat".
           SELECT F2 ASSIGN TO "PB1139A2.dat".
           SELECT F3 ASSIGN TO "PB1139A3.dat".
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
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3.
       D1P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "1234" TO R1
           WRITE R1
           CLOSE F1
           SORT SW ASCENDING KEY SK USING F1 GIVING F2
           DISPLAY "DONE"
           STOP RUN.
