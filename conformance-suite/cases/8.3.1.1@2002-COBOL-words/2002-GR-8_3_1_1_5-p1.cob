      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_5-p1
      *> rules: [2002-GR-8.3.1.1.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.5 p1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5) VALUE "hello".
       01 WS-NUM  PIC 9(3).
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION UPPER-CASE (WS-TEXT)
           COMPUTE WS-NUM = FUNCTION MAX (3 17 9)
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           COMPUTE WS-NUM = FUNCTION LENGTH (WS-TEXT)
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           STOP RUN.
