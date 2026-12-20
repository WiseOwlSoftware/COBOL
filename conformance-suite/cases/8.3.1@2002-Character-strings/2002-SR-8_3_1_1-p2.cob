      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-p2
      *> rules: [2002-SR-8.3.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1 p2 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE ALPHA AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ALPHA PIC 9 VALUE 3.
       01  ALPHA-E PIC X.
       PROCEDURE DIVISION.
       >>IF ALPHA = 5
           MOVE ALPHA TO ALPHA-E
           DISPLAY ALPHA-E
       >>END-IF
           STOP RUN.
