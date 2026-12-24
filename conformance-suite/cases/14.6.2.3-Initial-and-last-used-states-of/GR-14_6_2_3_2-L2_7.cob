      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_7
      *> rules: [GR-14.6.2.3.2-L2.7, GR-14.6.2.3.2-p3,
      *>    2014-GR-14.6.2.1.2.1-L2.6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2 GRL2.7 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-ITEM PIC X DYNAMIC LENGTH.
       01  L-NUM  PIC 9(4).
       01  L-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(D-ITEM) TO L-NUM
           MOVE L-NUM TO L-NUM-E
           DISPLAY "LEN=" L-NUM-E
           IF FUNCTION LENGTH(D-ITEM) = 0
               DISPLAY "INITIAL LENGTH ZERO"
           ELSE
               DISPLAY "INITIAL LENGTH NOT ZERO"
           END-IF
           DISPLAY "[" D-ITEM "]"
           STOP RUN.
