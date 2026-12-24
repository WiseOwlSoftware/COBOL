      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-5
      *> rules: [2002-SR-14.8.1.2-5]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.2 SR5 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR5: identifier-3 and identifier-4 shall be
      *> unsigned integer data items. WS-LIN and WS-COL are PIC 9(2), so
      *> the permitted form is used, but WS-LIN/COL/SUM are DISPLAYed
      *> unedited; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: 'the screen section, the screen
      *> format of the ACCEPT statement ... are dependent on the
      *> functionality of the processor.' Screen ACCEPT behaviour is
      *> left open; portably only acceptance of the form shows (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN   PIC 9(2) VALUE 5.
       01 WS-COL   PIC 9(2) VALUE 10.
       01 WS-SUM   PIC 9(3) VALUE 0.
       01 WS-FLD   PIC X(5) VALUE "HELLO".
       01 WS-FLAG  PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-FLD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
              ACCEPT SCR AT LINE WS-LIN COLUMN WS-COL
           END-IF
           ADD WS-LIN WS-COL GIVING WS-SUM
           IF WS-SUM = 15
              DISPLAY "SUM OK"
           ELSE
              DISPLAY "SUM BAD"
           END-IF
           DISPLAY WS-FLD
           STOP RUN.
