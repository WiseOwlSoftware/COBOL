*>--- conformance-case
*> id: pb1173-merge-key-pointer-control
*> rules: [SR-14.9.24.3-4, 2014-SR-14.9.23.2-4, 2002-SR-14.8.23.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1173-merge-key-pointer:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173MP-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173mp.tmp".
           SELECT MI1 ASSIGN TO "pb1173mp1.dat".
           SELECT MI2 ASSIGN TO "pb1173mp2.dat".
           SELECT MO1 ASSIGN TO "pb1173mpo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SPR USAGE POINTER.
       01 SPK PIC 9(8).
       FD MI1.
       01 M1R PIC X(8).
       FD MI2.
       01 M2R PIC X(8).
       FD MO1.
       01 MOR PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT MI1 MI2
           CLOSE MI1 MI2
           MERGE SW ASCENDING KEY SPK USING MI1 MI2 GIVING MO1
           DISPLAY "OK"
           STOP RUN.
