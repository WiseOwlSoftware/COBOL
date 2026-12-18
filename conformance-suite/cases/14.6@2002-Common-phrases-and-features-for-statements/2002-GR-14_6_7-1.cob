      *>--- conformance-case
      *> id: 2002-GR-14_6_7-1
      *> rules: [2002-GR-14.6.7-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.7 GR1 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9V9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0.9 TO X
           PERFORM CHECK-PARA
           MOVE 1.0 TO X
           PERFORM CHECK-PARA
           MOVE 1.5 TO X
           PERFORM CHECK-PARA
           MOVE 2.0 TO X
           PERFORM CHECK-PARA
           MOVE 2.1 TO X
           PERFORM CHECK-PARA
           STOP RUN.
       CHECK-PARA.
           EVALUATE X
               WHEN 1 THROUGH 2
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
