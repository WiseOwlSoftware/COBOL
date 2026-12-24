      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-12
      *> rules: [2002-GR-14.8.10.3-12]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR12 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR12: If two or more of these elementary screen
      *> items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition
      *> is set to exist; what the text leaves to the implementor, which
      *> this test does not show: B.3 item 1: the screen section and the
      *> screen format of DISPLAY 'are dependent on the functionality of
      *> the processor'. Whether a screen is shown, where, and how the
      *> device renders it is left open, so DISPLAY SCR output and its
      *> exception are not portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPOVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       01 WS-FLAG PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               DISPLAY SCR
           END-IF
           DISPLAY "ACCEPTED"
           STOP RUN.
