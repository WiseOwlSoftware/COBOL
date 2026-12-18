      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p2-legal
      *> rules: [2002-GR-8.8.4.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 p2 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"0110".
       01 B3 PIC 1(5) VALUE B"01100".
       PROCEDURE DIVISION.
           IF B1 = B3
               DISPLAY "BOOL EQUAL"
           ELSE
               DISPLAY "BOOL NOT EQUAL"
           END-IF
           STOP RUN.
