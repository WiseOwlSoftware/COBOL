      *>--- conformance-case
      *> id: 2002-GR-13_16_55_3-4
      *> rules: [2002-GR-13.16.55.3-4, 2002-SR-13.14.2-13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.55.3 GR4 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPBAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF.
          05 T-VAL PIC X(5).
       01 B-REC TYPE T-REC BASED.
       PROCEDURE DIVISION.
           ALLOCATE B-REC
           MOVE "HELLO" TO T-VAL OF B-REC
           DISPLAY T-VAL OF B-REC
           STOP RUN.
