*>--- conformance-case
*> id: pb1173-merge-key-variable-group-control
*> rules: [SR-14.9.24.3-4, 2014-SR-14.9.23.2-4]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
*> The control of
*> pb1173-merge-key-variable-group:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512MV-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512mv.tmp".
           SELECT MI1 ASSIGN TO "pb2512mv1.dat".
           SELECT MI2 ASSIGN TO "pb2512mv2.dat".
           SELECT MO1 ASSIGN TO "pb2512mvo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC 9.
          05 KVG.
             10 KD PIC X DYNAMIC LENGTH LIMIT 3.
       FD MI1
           RECORD IS VARYING IN SIZE FROM 1 TO 4 CHARACTERS.
       01 M1R PIC X(4).
       FD MI2
           RECORD IS VARYING IN SIZE FROM 1 TO 4 CHARACTERS.
       01 M2R PIC X(4).
       FD MO1
           RECORD IS VARYING IN SIZE FROM 1 TO 4 CHARACTERS.
       01 MOR PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT MI1 MI2
           CLOSE MI1 MI2
           MERGE SW ASCENDING KEY K1 USING MI1 MI2 GIVING MO1
           DISPLAY "OK"
           STOP RUN.
