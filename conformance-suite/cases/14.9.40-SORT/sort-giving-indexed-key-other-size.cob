      *>--- conformance-case
      *> id: sort-giving-indexed-key-other-size
      *> rules: [SR-14.9.40.3-9, 2014-SR-14.9.36.2-9,
      *>    2002-SR-14.8.36.2-9, 1985-SR-XI.4.4.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sort-giving-indexed-key-other-size-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR9. The key of the marked SORT statement
      *> begins at the first byte of the record, as the prime record key
      *> of the GIVING file does, and has one byte where the prime
      *> record key has two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTGKS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SRTGKS.tmp".
           SELECT F1 ASSIGN TO "SRTGKS1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "SRTGKS2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "SRTGKS3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X.
          05 SV PIC XXX.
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
<<         SORT SW ASCENDING KEY SK USING R1 GIVING F1
           DISPLAY "DONE"
           STOP RUN.
