      *>--- conformance-case
      *> id: sort-giving-random-access-second-file-control
      *> rules: [SR-12.4.5.5.2-1, 2014-SR-12.4.4.4.2-1,
      *>    2002-SR-12.3.4.4.2-1, 1985-SR-VIII.2.4.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of sort-giving-random-access-second-file:
      *> the access mode of R1 is DYNAMIC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGIVSCRK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SGIVSCRK.tmp".
           SELECT F1 ASSIGN TO "SGIVSC1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "SGIVSC2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "SGIVSC3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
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
           SORT SW ASCENDING KEY SK USING F1 GIVING F2 R1
           STOP RUN.
