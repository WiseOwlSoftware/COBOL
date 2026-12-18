      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_2
      *> rules: [2002-GR-9.2.3-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GRL2.2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4).
       01 WS-CRT-R REDEFINES WS-CRT.
          05 WS-KIND PIC X.
          05 WS-KEY  PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1005" TO WS-CRT
           PERFORM SHOW-STATUS
           MOVE "2012" TO WS-CRT
           PERFORM SHOW-STATUS
           STOP RUN.
       SHOW-STATUS.
           EVALUATE WS-KIND
             WHEN "1"
               DISPLAY "FUNCTION KEY " WS-KEY
             WHEN "2"
               DISPLAY "CONTEXT FUNCTION " WS-KEY
             WHEN OTHER
               DISPLAY "OTHER"
           END-EVALUATE.
