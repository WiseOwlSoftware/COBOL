      *>--- conformance-case
      *> id: 2014-SR-8_4_1_2_2-6
      *> rules: [2014-SR-8.4.1.2.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.1.2.2 SR6 (Subscripts). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC X OCCURS 4.
       PROCEDURE DIVISION.
           MOVE "DBCA" TO T
           SORT E (ALL) ASCENDING
           DISPLAY T
           STOP RUN.
