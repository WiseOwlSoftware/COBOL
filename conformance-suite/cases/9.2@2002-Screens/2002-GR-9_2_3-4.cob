      *>--- conformance-case
      *> id: 2002-GR-9_2_3-4
      *> rules: [2002-GR-9.2.3-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GR4 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.2.3 GR4
      *> 'Implementor-defined unsuccessful completion.'; GRL2.4 'CRT
      *> status = 9xxx ... The numeric value xxx is defined by the
      *> implementor.'; what the text leaves to the implementor, which
      *> this test does not show: GRL2.4 leaves to the implementor both
      *> when a 9xxx unsuccessful completion occurs and its xxx value.
      *> B.3 item 1 makes the screen section and ACCEPT screen depend on
      *> the processor, so no portable output can show this rule
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4) VALUE "0000".
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR1.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           STOP RUN.
