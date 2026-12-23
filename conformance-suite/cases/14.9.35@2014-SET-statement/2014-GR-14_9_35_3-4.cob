      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-4
      *> rules: [2014-GR-14.9.35.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.3 GR4 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETDN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9(2) OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           PERFORM 10 TIMES
               SET IX DOWN BY 999999999999999999
           END-PERFORM
           PERFORM 9 TIMES
               SET IX UP BY 999999999999999999
           END-PERFORM
           SET N TO IX
           DISPLAY "BACK-TO=" N
           STOP RUN.
