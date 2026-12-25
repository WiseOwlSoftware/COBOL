      *>--- conformance-case
      *> id: g85-sort-giving-random-access-control
      *> rules: [SR-12.4.5.5.2-1, 2014-SR-12.4.4.4.2-1,
      *>    2002-SR-12.3.4.4.2-1, 1985-SR-VIII.2.4.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g85-sort-giving-random-access:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994DBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994DBK.tmp".
           SELECT F1 ASSIGN TO "PB994D1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994D2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994D3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 99.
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
           STOP RUN.
       M2.
           SORT SW ASCENDING KEY SK USING F1 GIVING F2
           STOP RUN.
