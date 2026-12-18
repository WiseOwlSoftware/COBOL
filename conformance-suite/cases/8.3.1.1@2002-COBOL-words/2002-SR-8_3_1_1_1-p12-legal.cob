      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p12-legal
      *> rules: [2002-SR-8.3.1.1.1-p12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p12 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-ITEM PIC X(10) EXTERNAL AS "EXTDATA".
       PROCEDURE DIVISION.
           MOVE "EXT REF OK" TO EXT-ITEM
           DISPLAY EXT-ITEM
           STOP RUN.
       END PROGRAM EXTREF.
