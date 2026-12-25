      *>--- conformance-case
      *> id: pb994-sort-using-random-access-control
      *> rules: [SR-12.4.5.5.2-1, SR-14.9.40.3-12,
      *>    2014-SR-12.4.4.4.2-1, 2014-SR-14.9.36.2-12,
      *>    2002-SR-14.8.36.2-12, 2002-SR-12.3.4.4.2-1,
      *>    1985-SR-VIII.2.4.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb994-sort-using-random-access: the access mode of
      *> file-name-2 is sequential.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994D.tmp".
           SELECT F1 ASSIGN TO "PB994D1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994D2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994D3.dat"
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
