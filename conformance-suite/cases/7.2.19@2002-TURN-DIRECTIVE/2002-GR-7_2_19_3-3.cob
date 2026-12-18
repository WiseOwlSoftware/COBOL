      *>--- conformance-case
      *> id: 2002-GR-7_2_19_3-3
      *> rules: [2002-GR-7.2.19.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.19.3 GR3 (TURN directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9 OCCURS 3 TIMES.
       01 I PIC 9 VALUE 5.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BS SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BS-1.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           MOVE "123" TO T
           MOVE E (I) TO X
           DISPLAY "AFTER"
           STOP RUN.
