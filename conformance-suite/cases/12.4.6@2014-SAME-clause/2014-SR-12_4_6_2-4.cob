      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-4
      *> rules: [2014-SR-12.4.6.2-4, 2002-SR-12.3.6.2-4,
      *>    SR-12.4.6.4.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.4.6.2 SR4 (§2002:12.3.6.2 SR4, §2023:12.4.6.4.3 SR4):
      *> "The files specified in a given SAME clause need not all have
      *> the same organization or access."
      *> The sort-merge-area format names, beside its sort file, a
      *> sequential file, a relative file of random access and an
      *> indexed file of dynamic access.
      *> Fails if the clause is refused for files that differ in either.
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
