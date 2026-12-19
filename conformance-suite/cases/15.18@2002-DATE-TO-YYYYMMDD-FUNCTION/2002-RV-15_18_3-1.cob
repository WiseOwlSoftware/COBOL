      *>--- conformance-case
      *> id: 2002-RV-15_18_3-1
      *> rules: [2002-RV-15.18.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18.3 RV1 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2YMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RESULT    PIC 9(8).
       01  WS-WINDOW    PIC S9(4) VALUE -10.
       01  WS-RESULT-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION DATE-TO-YYYYMMDD (851003, 10, 2002)
             TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION DATE-TO-YYYYMMDD (981002, WS-WINDOW, 1994)
             TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION DATE-TO-YYYYMMDD (000229, 50, 2000)
             TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           STOP RUN.
