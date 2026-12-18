      *>--- conformance-case
      *> id: 2002-FMT-15_17_1-legal
      *> rules: [2002-FMT-15.17.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.17.1 (DATE-OF-INTEGER function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOIFORM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(8).
       01 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
           MOVE FUNCTION DATE-OF-INTEGER ( N ) TO D
           DISPLAY "FORM ACCEPTED"
           STOP RUN.
