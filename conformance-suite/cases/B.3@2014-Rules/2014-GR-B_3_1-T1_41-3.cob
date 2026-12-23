      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_41-3
      *> rules: [2014-GR-B.3.1-T1.41]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 41 (?). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2773 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OK-1 PIC X(2) VALUE "OK".
       01 XჷY PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY OK-1
           STOP RUN.
