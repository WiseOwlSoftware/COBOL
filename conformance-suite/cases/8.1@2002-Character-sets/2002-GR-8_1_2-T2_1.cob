      *>--- conformance-case
      *> id: 2002-GR-8_1_2-T2_1
      *> rules: [2002-GR-8.1.2-T2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2 Table 2 row 1 (Character sets). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWCASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 item-abc PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY item-abc.
           MOVE "WORLD" TO item-abc.
           DISPLAY item-abc.
           STOP RUN.
