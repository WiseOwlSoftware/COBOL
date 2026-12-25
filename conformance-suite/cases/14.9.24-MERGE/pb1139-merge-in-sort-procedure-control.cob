*>--- conformance-case
*> id: pb1139-merge-in-sort-procedure-control
*> rules: [SR-14.9.24.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of
*> pb1139-merge-in-sort-procedure:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139K-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139K.tmp".
           SELECT SW2 ASSIGN TO "PB1139Ks2.tmp".
           SELECT F1 ASSIGN TO "PB1139K1.dat".
           SELECT F2 ASSIGN TO "PB1139K2.dat".
           SELECT F3 ASSIGN TO "PB1139K3.dat".
           SELECT F4 ASSIGN TO "PB1139K4.dat".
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
       FD F4.
       01 R4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS LOADIT
               GIVING F3
           STOP RUN.
       LOADIT SECTION.
       L1.
           DISPLAY "D".
