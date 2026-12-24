      *>--- conformance-case
      *> id: 2002-GR-9_2_3-1
      *> rules: [2002-GR-9.2.3-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GR1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.2.3
      *> GR1: normal termination means the input statement succeeded.
      *> GRL2.1: CRT status = 0000 when the operator presses the enter
      *> key; it is set during an ACCEPT screen; what the text leaves to
      *> the implementor, which this test does not show: B.3 item 1: the
      *> CRT STATUS clause, the screen section and the screen ACCEPT
      *> 'are dependent on the functionality of the processor'. The
      *> status also depends on an operator keystroke, which is not
      *> deterministic in batch (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4) VALUE SPACES.
       01 WS-IN  PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(3) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CRT STATUS CLAUSE ACCEPTED"
           STOP RUN.
