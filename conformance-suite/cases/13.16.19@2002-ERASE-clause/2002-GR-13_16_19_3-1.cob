      *>--- conformance-case
      *> id: 2002-GR-13_16_19_3-1
      *> rules: [2002-GR-13.16.19.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.19.3 GR1 (ERASE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: a portion of the screen is cleared during the
      *> execution of a DISPLAY screen statement before data is
      *> transferred; the test never runs DISPLAY SCR-1 (WS-RUN = 0);
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: the screen section and the screen format
      *> of DISPLAY 'are dependent on the functionality of the
      *> processor'. What ERASE clears is screen state, which no
      *> portable line DISPLAY can show; only acceptance is portable
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERASETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(10) VALUE "ERASE OK".
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 PIC X(10) FROM WS-MSG ERASE EOL.
          05 LINE 2 COLUMN 1 VALUE "DONE" ERASE END OF SCREEN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           DISPLAY "DONE"
           STOP RUN.
