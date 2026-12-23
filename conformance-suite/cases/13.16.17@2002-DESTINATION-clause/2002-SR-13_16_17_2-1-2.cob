      *>--- conformance-case
      *> id: 2002-SR-13_16_17_2-1-2
      *> rules: [2002-SR-13.16.17.2-1, 2014-SR-13.18.18.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.2 SR1 (DESTINATION clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:13.16.17.2 SR1: a MOVE from IN-NUM (numeric integer) to
      *> OUT-ALPHA (alphabetic) is invalid (§2002:14.8.24.2 SR8, table
      *> 17), so the DESTINATION clause below shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTSR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-ALPHA PIC A(3).
       01 IN-REC.
          05 IN-NUM PIC 9(3) DESTINATION IS OUT-ALPHA.
       PROCEDURE DIVISION.
           VALIDATE IN-REC
           DISPLAY "DONE"
           STOP RUN.
