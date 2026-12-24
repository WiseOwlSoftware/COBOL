      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-26
      *> rules: [2002-SR-12.2.6.2-26]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR26 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR26: Data-name-2 shall be described in the
      *> working-storage or local-storage section as an alphanumeric
      *> data item 4 characters in length; what the text leaves to the
      *> implementor, which this test does not show: B.3: 'The CURSOR
      *> and CRT STATUS clauses in the SPECIAL-NAMES paragraph, the
      *> screen section ... are dependent on the functionality of the
      *> processor.' Support for CRT STATUS, and its effect, is left to
      *> the processor (WiseOwl COBOL's determination:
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
       01 WS-CRT PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCDEFG" TO WS-CRT
           DISPLAY WS-CRT
           IF FUNCTION LENGTH(WS-CRT) = 4
               DISPLAY "LEN 4"
           ELSE
               DISPLAY "LEN BAD"
           END-IF
           STOP RUN.
