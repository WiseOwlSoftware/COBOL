      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-9-dynamic-table
      *> rules: [2014-SR-13.18.38.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR9: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33K9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY G INDEXED BY IX.
             10 G.
                15 F PIC X.
                15 E OCCURS DYNAMIC CAPACITY IN C.
                   20 X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
