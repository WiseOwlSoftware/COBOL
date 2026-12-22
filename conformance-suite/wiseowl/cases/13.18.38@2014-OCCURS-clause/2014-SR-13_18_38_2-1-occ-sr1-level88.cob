      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-1-occ-sr1-level88
      *> rules: [2014-SR-13.18.38.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR1: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSR1LEVEL88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC X.
          88 C OCCURS 2 TIMES VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
