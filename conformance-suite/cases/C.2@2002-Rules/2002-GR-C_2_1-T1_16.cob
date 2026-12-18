      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_16
      *> rules: [2002-GR-C.2.1-T1.16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 16 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THAITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ก-ITEM PIC X(5) VALUE "FIRST".
       01 ข-ITEM PIC X(6) VALUE "SECOND".
       01 ฮ๙-ITEM PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY ก-ITEM.
           DISPLAY ข-ITEM.
           DISPLAY ฮ๙-ITEM.
           MOVE ข-ITEM TO ก-ITEM.
           DISPLAY ก-ITEM.
           STOP RUN.
