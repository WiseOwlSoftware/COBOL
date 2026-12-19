      *>--- conformance-case
      *> id: 2002-GR-8_6_5-p4
      *> rules: [2002-GR-8.6.5-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.5 p4 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECUR RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  L-E PIC X.
       LOCAL-STORAGE SECTION.
       01 L PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO N
           MOVE N TO L
           IF N < 3
               CALL "RECUR"
           END-IF
           MOVE L TO L-E
           DISPLAY L-E
           GOBACK.
