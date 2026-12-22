      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-4-occ-sr4-strong
      *> rules: [2014-SR-13.18.38.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR4: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSR4STRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TR TYPEDEF STRONG.
          05 T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
             10 G OCCURS 2.
                15 K PIC X.
       01 R TYPE TR.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
