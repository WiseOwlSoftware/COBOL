      *>--- conformance-case
      *> id: 2002-SR-8_8_3_2-2
      *> rules: [2002-SR-8.8.3.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.3.2 SR2 (Concatenation expressions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A  PIC X(160) VALUE
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB" &
           "CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC" &
           "DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           STOP RUN.
