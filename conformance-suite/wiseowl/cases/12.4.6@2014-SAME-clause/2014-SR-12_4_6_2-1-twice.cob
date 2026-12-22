      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-1-twice
      *> rules: [2014-SR-12.4.6.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.6.2 SR1: SORT and SORT-MERGE are equivalent: one sort
      *> file in a SORT clause and in a SORT-MERGE clause is named twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D61A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "ds1.tmp".
           SELECT F1 ASSIGN TO "ds1.dat".
           SELECT F2 ASSIGN TO "ds2.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR S1 F1
           SAME SORT-MERGE AREA FOR S1 F2.
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  S1-R PIC X.
       FD  F1.
       01  F1-R PIC X.
       FD  F2.
       01  F2-R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
