      *>--- conformance-case
      *> id: 2002-SR-14_8_10_2-3
      *> rules: [2002-SR-14.8.10.2-3]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.2 SR3 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR3: "Identifier-2 and identifier-3 shall be
      *> unsigned integer data items." Only acceptance of the form is
      *> portable; the test also DISPLAYs unedited numerics WS-LIN and
      *> WS-COL; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: "the screen section, ... and
      *> the screen format of the DISPLAY statement are dependent on the
      *> functionality of the processor." Whether screen DISPLAY is
      *> supported at all, and its effect, is left open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The program applies only to an implementation that claims
      *> the screen facility: "the screen section, the screen format
      *> of the ACCEPT statement, and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor" (§2002:B.3 item 1), which `requires` names. The
      *> .out is what such an implementation displays. One that does
      *> not claim it may refuse the program, as WiseOwl COBOL does
      *> with COBOL1560 and COBOL1707, and both are right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN  PIC 99  VALUE 5.
       01 WS-COL  PIC 999 VALUE 10.
       01 WS-FLAG PIC X   VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 VALUE "HI" LINE 1 COLUMN 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-LIN
           IF WS-FLAG = "Y"
              DISPLAY SCR AT LINE NUMBER WS-LIN
                             COLUMN NUMBER WS-COL
           END-IF
           IF WS-LIN = 6
              DISPLAY "LINE OK"
           ELSE
              DISPLAY "LINE BAD"
           END-IF
           IF WS-COL = 10
              DISPLAY "COL OK"
           ELSE
              DISPLAY "COL BAD"
           END-IF
           STOP RUN.
