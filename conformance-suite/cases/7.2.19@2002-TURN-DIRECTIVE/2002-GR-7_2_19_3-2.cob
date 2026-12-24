      *>--- conformance-case
      *> id: 2002-GR-7_2_19_3-2
      *> rules: [2002-GR-7.2.19.3-2, 2014-GR-7.3.20.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:7.2.19.3 GR2 (TURN directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAB-G.
          05 TAB-E PIC X OCCURS 3 TIMES.
       01 IDX PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1-P.
           DISPLAY "CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "X" TO TAB-E (IDX).
           DISPLAY "DONE".
           STOP RUN.
