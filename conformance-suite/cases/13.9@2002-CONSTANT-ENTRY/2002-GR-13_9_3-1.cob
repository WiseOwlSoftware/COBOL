      *>--- conformance-case
      *> id: 2002-GR-13_9_3-1
      *> rules: [2002-GR-13.9.3-1, 2014-GR-13.10.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.3 GR1 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONST1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GREETING CONSTANT AS "HELLO".
       01 NUM-C CONSTANT AS 42.
       01 WS-TEXT PIC X(5) VALUE GREETING.
       01 WS-NUM PIC 999.
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY GREETING.
           DISPLAY WS-TEXT.
           COMPUTE WS-NUM = NUM-C + 1.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E.
           STOP RUN.
