      *>--- conformance-case
      *> id: pb994-merge-giving-indexed-first-key-descending-control
      *> rules: [SR-14.9.24.3-10, 2014-SR-14.9.23.2-10,
      *>    2002-SR-14.8.23.2-10, 1985-SR-XI.4.1.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb994-merge-giving-indexed-first-key-descending:
      *> the first key is ASCENDING where the GIVING file is
      *> indexed, and the second DESCENDING. The second MERGE has a
      *> DESCENDING first key and a sequential GIVING file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994C-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994C.tmp".
           SELECT F1 ASSIGN TO "PB994C1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994C2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994C3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
           SELECT S1 ASSIGN TO "PB994C4.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 99.
          05 SV PIC 99.
       FD F1.
       01 FR1.
          05 IK PIC XX.
          05 IV PIC XX.
       FD F2.
       01 FR2.
          05 IK2 PIC XX.
          05 IV2 PIC XX.
       FD R1.
       01 RR1 PIC X(4).
       FD S1.
       01 SR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 99.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F2 R1
           CLOSE F2 R1
           MERGE SW ASCENDING KEY SK DESCENDING KEY SV
               USING F2 R1 GIVING F1
           MERGE SW DESCENDING KEY SK
               USING F2 R1 GIVING S1
           DISPLAY "OK"
           STOP RUN.
