      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-4
      *> rules: [2014-SR-12.4.6.2-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.6.2 SR4 (SAME clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Witness for 2014-SR-12.4.6.2-4: a sort-merge-area SAME clause
      *> over files of three organizations and access modes (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESR4S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "s4s.dat".
           SELECT F1 ASSIGN TO "s4a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "s4b.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT F3 ASSIGN TO "s4c.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS F3-K.
       I-O-CONTROL.
           SAME SORT AREA FOR S1 F1 F2 F3.
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 S1-REC PIC X(4).
       FD F1.
       01 F1-REC PIC X(4).
       FD F2.
       01 F2-REC PIC X(4).
       FD F3.
       01 F3-REC.
          05 F3-K PIC X(2).
          05 F3-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
