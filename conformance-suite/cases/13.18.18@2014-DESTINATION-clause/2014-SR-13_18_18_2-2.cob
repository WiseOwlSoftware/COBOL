      *>--- conformance-case
      *> id: 2014-SR-13_18_18_2-2
      *> rules: [2014-SR-13.18.18.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.18.2 SR2 (DESTINATION clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9097 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2SELF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9 DESTINATION M.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
