      *>--- conformance-case
      *> id: 2002-GR-9_2_4-p1
      *> rules: [2002-GR-9.2.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.4 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.2.4 p1:
      *> terminals 'use the concept of a cursor to indicate the position
      *> on the screen'. The test DISPLAYs only VALUE-clause data, with
      *> no ACCEPT screen and no cursor; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 1: 'The
      *> CURSOR and CRT STATUS clauses in the SPECIAL-NAMES paragraph,
      *> the screen section, the screen format of the ACCEPT
      *> statement...are dependent on the functionality of the
      *> processor'. So the cursor and the CURSOR clause need not be
      *> supported (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CURSOR-POS.
          05 CURSOR-LINE PIC 999 VALUE 3.
          05 CURSOR-COL  PIC 999 VALUE 12.
       01 E-LINE PIC ZZ9.
       01 E-COL  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CURSOR-LINE TO E-LINE
           MOVE CURSOR-COL TO E-COL
           DISPLAY "CURSOR " E-LINE "," E-COL
           STOP RUN.
