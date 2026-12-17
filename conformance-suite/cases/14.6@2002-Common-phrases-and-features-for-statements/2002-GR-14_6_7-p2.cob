      *>--- conformance-case
      *> id: 2002-GR-14_6_7-p2
      *> rules: [2002-GR-14.6.7-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.7 p2 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           EVALUATE N
             WHEN 1 THROUGH 5
               DISPLAY "IN"
             WHEN OTHER
               DISPLAY "OUT"
           END-EVALUATE
           MOVE 5 TO N
           EVALUATE N
             WHEN 1 THROUGH 5
               DISPLAY "IN"
             WHEN OTHER
               DISPLAY "OUT"
           END-EVALUATE
           MOVE 6 TO N
           EVALUATE N
             WHEN 1 THROUGH 5
               DISPLAY "IN"
             WHEN OTHER
               DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
