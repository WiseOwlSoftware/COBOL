      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-16
      *> rules: [2002-GR-12.2.6.3-16]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR16 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR26: Data-name-2 shall be ... an alphanumeric
      *> data item 4 characters in length (test uses X(3)); GR16:
      *> updated during the execution of an ACCEPT screen statement;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: the CURSOR and CRT STATUS clauses, the
      *> screen section, the screen ACCEPT 'are dependent on the
      *> functionality of the processor'. Whether a screen ACCEPT runs,
      *> and what it puts in the CRT status, is left open (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTSTAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4) VALUE "XXXX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-CRT
           STOP RUN.
