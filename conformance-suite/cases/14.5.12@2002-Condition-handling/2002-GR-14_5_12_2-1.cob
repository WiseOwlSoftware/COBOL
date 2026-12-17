      *>--- conformance-case
      *> id: 2002-GR-14_5_12_2-1
      *> rules: [2002-GR-14.5.12.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.2 GR1 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDATA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-GROUP.
          05 W-NUM PIC 9(3).
       PROCEDURE DIVISION.
           MOVE "ABC" TO W-GROUP.
           IF W-NUM IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
