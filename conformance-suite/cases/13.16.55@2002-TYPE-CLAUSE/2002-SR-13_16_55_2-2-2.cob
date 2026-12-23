      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-2-2
      *> rules: [2002-SR-13.16.55.2-2, 2014-SR-13.18.57.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR2 (TYPE clause). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1537 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:13.16.55.2 SR2: "A data description entry in which a TYPE
      *> clause is specified shall not be followed immediately by a
      *> subordinate data description entry or a level 88 entry."
      *> FIRST-P TYPE PAIR-T is followed immediately by 10 EXTRA, a
      *> subordinate entry: refused. Control: 2002-SR-13_16_55_2-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF.
          05 PA PIC X(3).
          05 PB PIC X(2).
       01 REC1.
          05 FIRST-P TYPE PAIR-T.
             10 EXTRA PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
