      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-p1-legal
      *> rules: [2002-SR-8.3.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1 p1 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COBWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS_ITEM-WITH-UNDERSCORE_AND-31C PIC X(5) VALUE "HELLO".
       01 A_B PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
       MAIN_PARA.
           DISPLAY WS_ITEM-WITH-UNDERSCORE_AND-31C
           ADD 1 TO A_B
           DISPLAY A_B
           STOP RUN.
