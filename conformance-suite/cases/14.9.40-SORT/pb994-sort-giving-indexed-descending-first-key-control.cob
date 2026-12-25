      *>--- conformance-case
      *> id: pb994-sort-giving-indexed-descending-first-key-control
      *> rules: [SR-14.9.40.3-9, 2014-SR-14.9.36.2-9,
      *>    2002-SR-14.8.36.2-9, 1985-SR-XI.4.4.3-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb994-sort-giving-indexed-descending-first-key: the
      *> first key of an indexed GIVING file is ascending.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994A.tmp".
           SELECT F1 ASSIGN TO "PB994A1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994A2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994A3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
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
       WORKING-STORAGE SECTION.
       01 RK PIC 99.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT R1
           MOVE "0102" TO RR1
           WRITE RR1 INVALID KEY CONTINUE END-WRITE
           CLOSE R1
           SORT SW ASCENDING KEY SK USING R1 GIVING F1
           DISPLAY "DONE"
           STOP RUN.
