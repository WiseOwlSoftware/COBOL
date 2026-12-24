      *>--- conformance-case
      *> id: 2002-GR-C_2_2-p1
      *> rules: [2002-GR-C.2.2-p1, 2014-GR-B.3.2-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.2 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTC22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS·ITEM PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY WS·ITEM.
           STOP RUN.
