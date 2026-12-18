      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-12
      *> rules: [2002-SR-13.16.33.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.2 SR12 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN PIC 99 VALUE 3.
       SCREEN SECTION.
       01 SCR1.
          05 FILLER LINE NUMBER IS WS-LIN
             COLUMN NUMBER IS 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 2 TO WS-LIN
           DISPLAY WS-LIN
           DISPLAY "LINE CLAUSE OK"
           STOP RUN.
