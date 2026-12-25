*>--- conformance-case
*> id: pb1139-merge-same-area-control
*> rules: [SR-14.9.24.3-11, 2014-SR-14.9.23.2-11, 2002-SR-14.8.23.2-11,
*>    1985-SR-XI.4.1.3-8]
*> accept: {from: 85}
*> source-format: free
*>---
*> The control of
*> pb1139-merge-same-area:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139I-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139I.tmp".
           SELECT SW2 ASSIGN TO "PB1139Is2.tmp".
           SELECT F1 ASSIGN TO "PB1139I1.dat".
           SELECT F2 ASSIGN TO "PB1139I2.dat".
           SELECT F3 ASSIGN TO "PB1139I3.dat".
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
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3
           DISPLAY "OK"
           STOP RUN.
