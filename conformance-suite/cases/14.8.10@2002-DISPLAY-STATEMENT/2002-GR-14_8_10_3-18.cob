      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-18
      *> rules: [2002-GR-14.8.10.3-18]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR18 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR18: if EC-SCREEN-FIELD-OVERLAP... exists during
      *> the DISPLAY statement, ... upon completion, the execution of
      *> the DISPLAY statement is considered unsuccessful; what the text
      *> leaves to the implementor, which this test does not show: B.3:
      *> 'the screen section, ... and the screen format of the DISPLAY
      *> statement are dependent on the functionality of the processor.'
      *> Whether and how the screen DISPLAY runs, and how its output
      *> mixes with line DISPLAY, is left open (WiseOwl COBOL's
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
       PROGRAM-ID. GR18W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "ABC".
          05 LINE 1 COLUMN 2 VALUE "XY".
       PROCEDURE DIVISION.
           IF WS-FLAG = 1
               DISPLAY SCR
                   ON EXCEPTION DISPLAY "UNSUCCESSFUL"
                   NOT ON EXCEPTION DISPLAY "SUCCESSFUL"
               END-DISPLAY
           END-IF
           DISPLAY "ACCEPTED"
           STOP RUN.
