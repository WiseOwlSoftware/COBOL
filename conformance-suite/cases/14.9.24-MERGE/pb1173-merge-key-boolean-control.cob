*>--- conformance-case
*> id: pb1173-merge-key-boolean-control
*> rules: [SR-14.9.24.3-4, 2014-SR-14.9.23.2-4, 2002-SR-14.8.23.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1173-merge-key-boolean:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512MB-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512mb.tmp".
           SELECT MI1 ASSIGN TO "pb2512mb1.dat".
           SELECT MI2 ASSIGN TO "pb2512mb2.dat".
           SELECT MO1 ASSIGN TO "pb2512mbo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC 9.
          05 KB PIC 1 USAGE BIT.
       FD MI1.
       01 M1R PIC X(2).
       FD MI2.
       01 M2R PIC X(2).
       FD MO1.
       01 MOR PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT MI1 MI2
           CLOSE MI1 MI2
           MERGE SW ASCENDING KEY K1 USING MI1 MI2 GIVING MO1
           DISPLAY "OK"
           STOP RUN.
