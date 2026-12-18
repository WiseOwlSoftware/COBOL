      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_7-p1
      *> rules: [2002-GR-8.3.1.1.1.7-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.7 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MY-CONST CONSTANT AS 42.
       01  MY-TEXT CONSTANT AS "HELLO".
       01  WS-N PIC 999.
       PROCEDURE DIVISION.
           MOVE MY-CONST TO WS-N
           ADD MY-CONST TO WS-N
           DISPLAY WS-N
           DISPLAY MY-TEXT
           STOP RUN.
