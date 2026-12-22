      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-3-occ-sr3-subject-second
      *> rules: [2014-SR-13.18.38.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR3: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSR3SUBJECTSECOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY K T INDEXED BY IX.
             10 K PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
