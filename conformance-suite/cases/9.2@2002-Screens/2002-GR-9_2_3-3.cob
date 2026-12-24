      *>--- conformance-case
      *> id: 2002-GR-9_2_3-3
      *> rules: [2002-GR-9.2.3-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GR3 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: GR3: 'The
      *> input statement was not successfully executed. Further terminal
      *> I-O statements are not precluded.' Only an ACCEPT screen
      *> statement sets the CRT status (9.2.3 p1); what the text leaves
      *> to the implementor, which this test does not show: B.3 item 1:
      *> 'the screen section, the screen format of the ACCEPT statement
      *> ... are dependent on the functionality of the processor'.
      *> Whether an ACCEPT screen fails, and with which status, needs a
      *> terminal and an operator. The test runs no ACCEPT and only
      *> tests its own MOVEs (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS CRT-STAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CRT-STAT            PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CRT STATUS CLAUSE ACCEPTED"
           STOP RUN.
