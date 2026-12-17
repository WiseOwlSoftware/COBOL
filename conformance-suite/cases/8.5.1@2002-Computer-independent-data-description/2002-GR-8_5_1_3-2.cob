      *>--- conformance-case
      *> id: 2002-GR-8_5_1_3-2
      *> rules: [2002-GR-8.5.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.3 GR2 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SURR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PAIR PIC N(2) VALUE NX"D83DDE00".
       01 WS-ONE  PIC N(1).
       01 WS-CNT  PIC 9(2) VALUE 0.
       01 WS-LEN  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
           INSPECT WS-PAIR TALLYING WS-CNT FOR CHARACTERS.
           DISPLAY WS-CNT.
           MOVE FUNCTION LENGTH(WS-PAIR) TO WS-LEN.
           DISPLAY WS-LEN.
           MOVE WS-PAIR TO WS-ONE.
           IF WS-ONE = NX"D83D"
               DISPLAY "HIGH HALF KEPT"
           ELSE
               DISPLAY "OTHER"
           END-IF.
           STOP RUN.
