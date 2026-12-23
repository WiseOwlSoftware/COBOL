      *>--- conformance-case
      *> id: 2014-SR-13_18_41_2-1-2
      *> rules: [2014-SR-13.18.41.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.41.2 SR1 (PRESENT WHEN clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9097 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       01 S-REC TYPEDEF STRONG.
           05 S-F PIC X VALUE "A".
       01 O-REC TYPEDEF STRONG.
           05 S-G TYPE S-REC PRESENT WHEN W = 1.
       01 G TYPE O-REC.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
