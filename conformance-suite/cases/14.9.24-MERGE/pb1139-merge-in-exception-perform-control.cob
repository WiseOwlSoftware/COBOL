*>--- conformance-case
*> id: pb1139-merge-in-exception-perform-control
*> rules: [SR-14.9.24.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of
*> pb1139-merge-in-exception-perform:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139L-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139L.tmp".
           SELECT SW2 ASSIGN TO "PB1139Ls2.tmp".
           SELECT F1 ASSIGN TO "PB1139L1.dat".
           SELECT F2 ASSIGN TO "PB1139L2.dat".
           SELECT F3 ASSIGN TO "PB1139L3.dat".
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
       MAIN SECTION.
       M1.
           PERFORM
               DISPLAY "D"
           WHEN EC-ALL
               CONTINUE
           END-PERFORM
           STOP RUN.
