      *>--- conformance-case
      *> id: pb1139-sort-in-sort-procedure-control
      *> rules: [SR-14.9.40.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Control of pb1139-sort-in-sort-procedure: the SORT statement
      *> stands outside the input procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139C.tmp".
           SELECT SW2 ASSIGN TO "PB1139Cs2.tmp".
           SELECT F1 ASSIGN TO "PB1139C1.dat".
           SELECT F2 ASSIGN TO "PB1139C2.dat".
           SELECT F3 ASSIGN TO "PB1139C3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC 9(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "1234" TO R1
           WRITE R1
           CLOSE F1
           SORT SW2 ASCENDING KEY SK2 USING F1 GIVING F2
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS LOADIT
               GIVING F3
           DISPLAY "DONE"
           STOP RUN.
       LOADIT SECTION.
       L1.
           MOVE 4321 TO SK
           RELEASE SR.
