      *>--- conformance-case
      *> id: 2002-GR-8_5_1_3-2
      *> rules: [2002-GR-8.5.1.3-2, 2014-GR-8.5.1.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: GnuCOBOL's 04 is wrong (a PIC N(2) item has 2
      *> national character positions whatever its content), but the
      *> test as a whole rests on implementor choices: how many hex
      *> digits of NX"D83DDE00" make one national character (8.3.1.2.4.2
      *> SR5) and that the national set is UTF-16 (8.5.1.3 applies 'when
      *> ISO/IEC 10646 is chosen'); under a 8-digit implementor NX"D83D"
      *> is not even legal. Withdraw.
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
       01  WS-CNT-E PIC Z9.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS-PAIR TALLYING WS-CNT FOR CHARACTERS.
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E.
           MOVE FUNCTION LENGTH(WS-PAIR) TO WS-LEN.
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E.
           MOVE WS-PAIR TO WS-ONE.
           IF WS-ONE = NX"D83D"
               DISPLAY "HIGH HALF KEPT"
           ELSE
               DISPLAY "OTHER"
           END-IF.
           STOP RUN.
