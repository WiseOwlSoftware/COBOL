      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-4-occ-sr4-bit
      *> rules: [2014-SR-13.18.38.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR4: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSR4BIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
             10 G GROUP-USAGE BIT OCCURS 2.
                15 K PIC 1(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
