      *>--- conformance-case
      *> id: 2014-SR-8_8_4_2_3-T6_2
      *> rules: [2014-SR-8.8.4.2.3-T6.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.2.3 Table 6 row 2 (Complex conditions). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1719 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r29 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T62F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF OR A = 1
               DISPLAY "Y".
           STOP RUN.
