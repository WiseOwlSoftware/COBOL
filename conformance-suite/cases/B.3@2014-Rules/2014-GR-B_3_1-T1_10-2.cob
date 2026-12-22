      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_10-2
      *> rules: [2014-GR-B.3.1-T1.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 10 (?). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2773 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31R10F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OK-1 PIC X(2) VALUE "OK".
       01 ܑAB PIC X VALUE "Y".
       PROCEDURE DIVISION.
           DISPLAY OK-1.
           STOP RUN.
