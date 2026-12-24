      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-15
      *> rules: [2002-GR-12.2.6.3-15]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR15 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR25: data-name-1 ... elementary unsigned integer
      *> of 6 digits ... usage display; GR15: content specifies cursor
      *> position at beginning of ACCEPT screen; what the text leaves to
      *> the implementor, which this test does not show: B.3 item 1:
      *> 'The CURSOR and CRT STATUS clauses ... the screen format of the
      *> ACCEPT statement ... are dependent on the functionality of the
      *> processor'. Whether and how ACCEPT screen uses and updates the
      *> cursor item is left open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CURSOR-POS PIC 9(6) VALUE 000305.
       01  CURSOR-ED PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CURSOR-POS TO CURSOR-ED.
           DISPLAY CURSOR-ED.
           STOP RUN.
