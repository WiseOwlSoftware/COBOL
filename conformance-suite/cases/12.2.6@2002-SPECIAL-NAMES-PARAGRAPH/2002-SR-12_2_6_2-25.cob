      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-25
      *> rules: [2002-SR-12.2.6.2-25]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR25 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR25: data-name-1 ... an alphanumeric group item
      *> consisting of two elementary unsigned integers of 3 digits
      *> described implicitly or explicitly as usage display; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 1: 'The CURSOR and CRT STATUS clauses in the
      *> SPECIAL-NAMES paragraph ... are dependent on the functionality
      *> of the processor.' Whether the clause is supported at all is
      *> left open. The original also DISPLAYs unedited numerics and a
      *> numeric group (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR25.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CURSOR-POS.
          05 CURSOR-LINE PIC 9(3) USAGE DISPLAY.
          05 CURSOR-COL  PIC 9(3).
       01 ED-LINE PIC ZZ9.
       01 ED-COL  PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 12 TO CURSOR-LINE
           MOVE 34 TO CURSOR-COL
           MOVE CURSOR-LINE TO ED-LINE
           MOVE CURSOR-COL TO ED-COL
           DISPLAY ED-LINE
           DISPLAY ED-COL
           STOP RUN.
