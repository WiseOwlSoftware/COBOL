      *>--- conformance-case
      *> id: 2002-SR-6_2_6_2-p1-2
      *> rules: [2002-SR-6.2.6.2-p1, 2014-SR-6.3.6.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.6.2 p1 (Comments). A refusal: the rule forbids line 5
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL2689 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INLFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(12) VALUE "AB"- *> not here
           "CD".
       PROCEDURE DIVISION.
           DISPLAY X.
           STOP RUN.
