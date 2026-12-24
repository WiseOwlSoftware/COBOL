      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-2
      *> rules: [2002-GR-8.5.2.9-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4, 2002-B.3-5]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.9 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A BINARY-LONG VALUE 42.
       01 C BINARY-CHAR VALUE 2.
       01 B FLOAT-LONG VALUE 3.
       01 E PIC 99.9.
       01 F PIC 9.
       01  F-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE A = A + B.
           MOVE A TO E.
           DISPLAY E.
           MOVE C TO F.
           MOVE F TO F-E
           DISPLAY F-E.
           STOP RUN.
