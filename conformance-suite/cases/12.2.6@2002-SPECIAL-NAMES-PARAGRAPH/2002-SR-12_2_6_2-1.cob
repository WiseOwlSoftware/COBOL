      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-1
      *> rules: [2002-SR-12.2.6.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR1 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR25: data-name-1 shall be an elementary unsigned
      *> integer of 6 digits (or two 3-digit integers); the test uses
      *> PIC 9(4) and DISPLAYs that numeric item; what the text leaves
      *> to the implementor, which this test does not show: B.3: 'The
      *> CURSOR and CRT STATUS clauses in the SPECIAL-NAMES paragraph,
      *> the screen section ... are dependent on the functionality of
      *> the processor' — whether a processor supports the clauses SR1
      *> governs is open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CURSOR
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CURSOR PIC 9(6) VALUE 1001.
       01 WS-CRT PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
           DISPLAY WS-CRT
           DISPLAY "CURSOR AND CRT STATUS OK"
           STOP RUN.
