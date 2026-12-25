      *>--- conformance-case
      *> id: 2002-GR-14_6_5-p3
      *> rules: [2002-GR-14.6.5-p3, 2014-GR-14.7.5-p3,
      *>    2002-GR-14.8.24.3-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.6.5 p3 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STAB.
          05 S-ENT OCCURS 2 TIMES.
             10 N PIC 9.
             10 V PIC X.
       01 CTL.
          05 N PIC 9.
          05 V PIC X.
       01  N-E1 PIC X.
       PROCEDURE DIVISION.
           MOVE 2 TO N OF S-ENT (1)
           MOVE "A" TO V OF S-ENT (1)
           MOVE 3 TO N OF S-ENT (2)
           MOVE "B" TO V OF S-ENT (2)
           MOVE 1 TO N OF CTL
           MOVE SPACE TO V OF CTL
           MOVE CORRESPONDING S-ENT (N OF CTL) TO CTL
           MOVE N OF CTL TO N-E1
           DISPLAY N-E1
           DISPLAY V OF CTL
           STOP RUN.
