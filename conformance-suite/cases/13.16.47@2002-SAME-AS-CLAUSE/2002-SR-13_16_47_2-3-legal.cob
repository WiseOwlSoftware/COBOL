      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-3-legal
      *> rules: [2002-SR-13.16.47.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR3 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-ITEM PIC X(2).
       01 A-REC.
          05 A-X PIC X(3).
          05 A-Y SAME AS C-ITEM.
       01 B-REC SAME AS A-REC.
       PROCEDURE DIVISION.
           MOVE "123QQ" TO A-REC
           MOVE "QQ" TO C-ITEM
           MOVE "ABCDE" TO B-REC
           DISPLAY A-X OF B-REC
           DISPLAY A-Y OF B-REC
           DISPLAY C-ITEM
           STOP RUN.
