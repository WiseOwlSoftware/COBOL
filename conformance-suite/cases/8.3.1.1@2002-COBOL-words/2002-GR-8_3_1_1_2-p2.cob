      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2-p2
      *> rules: [2002-GR-8.3.1.1.2-p2]
      *> accept: [2002]
      *> files: [MYTEXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2 p2 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MYTEXT PIC X(4) VALUE "TEXT".
       COPY MYTEXT.
       PROCEDURE DIVISION.
           DISPLAY MYTEXT
           DISPLAY WS-MSG
           DISPLAY WS-NUM
           STOP RUN.
