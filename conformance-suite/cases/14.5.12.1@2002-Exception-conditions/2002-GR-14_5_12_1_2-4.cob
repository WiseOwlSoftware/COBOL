      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-4
      *> rules: [2002-GR-14.5.12.1.2-4, 2014-GR-14.6.12.1.2-4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.2 GR4 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXC4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           MOVE "A" TO ELT (IX)
           DISPLAY "AFTER"
           STOP RUN.
