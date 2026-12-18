      *>--- conformance-case
      *> id: 2002-GR-8_5_2_10-p2
      *> rules: [2002-GR-8.5.2.10-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.10 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM   PIC 9(3)V99 VALUE 12.5.
       01 WS-ED    PIC ZZ9.99.
       01 WS-BACK  PIC 9(3)V99.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY "[" WS-ED "]"
           MOVE WS-ED TO WS-BACK
           DISPLAY "[" WS-BACK "]"
           STOP RUN.
