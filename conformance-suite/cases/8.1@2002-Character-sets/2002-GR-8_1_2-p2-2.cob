      *>--- conformance-case
      *> id: 2002-GR-8_1_2-p2-2
      *> rules: [2002-GR-8.1.2-p2, 2014-GR-8.1.2-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2 p2 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTLET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STRASSE-ß PIC X(5) VALUE "HELLO".
       01 CAFÉ PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
           DISPLAY STRASSE-ß.
           DISPLAY café.
           STOP RUN.
