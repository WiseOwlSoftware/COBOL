      *>--- conformance-case
      *> id: 2002-RV-15_39_3-4
      *> rules: [2002-RV-15.39.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.39.3 RV4 (LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 3.
       01 G.
          05 E PIC X(2) OCCURS 1 TO 10 TIMES DEPENDING ON N.
       01 L PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(G) TO L
           DISPLAY L
           MOVE 5 TO N
           MOVE FUNCTION LENGTH(G) TO L
           DISPLAY L
           STOP RUN.
