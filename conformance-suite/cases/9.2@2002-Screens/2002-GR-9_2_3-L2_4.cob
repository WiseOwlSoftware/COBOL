      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_4
      *> rules: [2002-GR-9.2.3-L2.4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GRL2.4 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: CRT
      *> status = 9xxx. An implementor-defined condition exists. The
      *> numeric value xxx is defined by the implementor; what the text
      *> leaves to the implementor, which this test does not show: 'An
      *> implementor-defined condition exists. The numeric value xxx is
      *> defined by the implementor': which conditions yield 9xxx and
      *> what xxx is are open. B.3 item 1 also leaves the CRT STATUS
      *> clause and ACCEPT screen to the processor (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
           DISPLAY "CRT STATUS CLAUSE ACCEPTED " WS-CRT
           STOP RUN.
