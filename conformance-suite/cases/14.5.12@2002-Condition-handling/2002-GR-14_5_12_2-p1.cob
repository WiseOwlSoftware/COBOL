      *>--- conformance-case
      *> id: 2002-GR-14_5_12_2-p1
      *> rules: [2002-GR-14.5.12.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.2 p1 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INCOMPAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           ADD 10 TO N
           DISPLAY N
           IF N = 15
               DISPLAY "VALID"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
