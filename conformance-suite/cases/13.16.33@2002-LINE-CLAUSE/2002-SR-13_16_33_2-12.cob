      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-12
      *> rules: [2002-SR-13.16.33.2-12]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.2 SR12 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR12: Identifier-1 shall be described in the ...
      *> working-storage ... section as an elementary unsigned integer
      *> data item. The test also DISPLAYs unedited numeric WS-LIN; what
      *> the text leaves to the implementor, which this test does not
      *> show: B.3 item 1: 'the screen section ... dependent on the
      *> functionality of the processor'. Whether a screen section is
      *> supported is the processor's, so only acceptance of the form
      *> can be shown; nothing is DISPLAYed on a screen (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN PIC 99 VALUE 3.
       01 WS-ED PIC Z9.
       SCREEN SECTION.
       01 SCR1.
          05 FILLER LINE NUMBER IS WS-LIN
             COLUMN NUMBER IS 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 2 TO WS-LIN
           MOVE WS-LIN TO WS-ED
           DISPLAY WS-ED
           DISPLAY "LINE CLAUSE OK"
           STOP RUN.
