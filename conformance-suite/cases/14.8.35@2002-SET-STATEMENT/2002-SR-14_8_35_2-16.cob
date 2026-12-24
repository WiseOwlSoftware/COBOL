      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-16
      *> rules: [2002-SR-14.8.35.2-16]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR16 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR16: HIGHLIGHT and LOWLIGHT shall not both be
      *> specified in the same SET statement. The test uses each alone,
      *> the permitted form; only acceptance and continued execution can
      *> show; what the text leaves to the implementor, which this test
      *> does not show: B.3 item 1: 'the screen section ... and the
      *> screen format of the DISPLAY statement are dependent on the
      *> functionality of the processor.' Format 6 needs a screen item,
      *> so acceptance is the processor's. Also DISPLAY WS-N shows an
      *> unedited numeric (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETHL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SCR-1.
          05 SCR-F LINE 1 COLUMN 1 PIC X(5) FROM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SCR-F ATTRIBUTE HIGHLIGHT ON
           DISPLAY "SET 1 DONE"
           SET SCR-F ATTRIBUTE LOWLIGHT OFF
           DISPLAY "SET 2 DONE"
           SET SCR-F ATTRIBUTE HIGHLIGHT OFF BLINK ON
           DISPLAY "SET 3 DONE"
           STOP RUN.
