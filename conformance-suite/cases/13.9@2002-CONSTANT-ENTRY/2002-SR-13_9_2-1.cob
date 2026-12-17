      *>--- conformance-case
      *> id: 2002-SR-13_9_2-1
      *> rules: [2002-SR-13.9.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR1 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RATE CONSTANT AS 1.50.
       01 WS-EDIT PIC 9.99.
       PROCEDURE DIVISION.
           MOVE RATE TO WS-EDIT
           DISPLAY WS-EDIT
           STOP RUN.
