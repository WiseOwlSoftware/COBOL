      *>--- conformance-case
      *> id: 2002-SR-13_9_2-8-legal
      *> rules: [2002-SR-13.9.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR8 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE MYVAL AS "HELLO"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MY-CONST-X PIC X(5).
       01 MY-CONST CONSTANT FROM MYVAL.
       PROCEDURE DIVISION.
           MOVE MY-CONST TO MY-CONST-X
           DISPLAY MY-CONST-X
           STOP RUN.
