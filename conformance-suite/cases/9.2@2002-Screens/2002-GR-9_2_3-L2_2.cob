      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_2
      *> rules: [2002-GR-9.2.3-L2.2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GRL2.2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: CRT
      *> status 1xxx/2xxx is set only when 'Termination was achieved by
      *> the operator pressing a function key' during an ACCEPT screen
      *> statement; the test only MOVEs strings; what the text leaves to
      *> the implementor, which this test does not show: B.3: 'The
      *> CURSOR and CRT STATUS clauses in the SPECIAL-NAMES paragraph,
      *> the screen section, the screen format of the ACCEPT statement
      *> ... are dependent on the functionality of the processor';
      *> function-key termination also needs an operator (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CRT STATUS DECLARED"
           STOP RUN.
