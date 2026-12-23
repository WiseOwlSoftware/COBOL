      *>--- conformance-case
      *> id: 2014-SR-8_7_3-p1-2
      *> rules: [2014-SR-8.7.3-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.7.3 p1 (Operators). A refusal: the rule forbids line 10
      *> of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL2993 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 C PIC 99.
       01 X PIC X(4).
       PROCEDURE DIVISION.
           MOVE "CD" &SPACE TO X
           STOP RUN.
