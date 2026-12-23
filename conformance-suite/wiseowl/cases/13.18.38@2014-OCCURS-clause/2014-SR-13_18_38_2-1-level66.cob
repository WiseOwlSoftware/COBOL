      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-1-level66
      *> rules: [2014-SR-13.18.38.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR1: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33L66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X.
          05 B PIC X.
       66 R RENAMES A THRU B OCCURS 2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
