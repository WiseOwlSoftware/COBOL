      *>--- conformance-case
      *> id: 2002-GR-13_16_47_3-2
      *> rules: [2002-GR-13.16.47.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.3 GR2 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
          05 A-NAME PIC X(5).
          05 A-SUB.
             10 A-NUM PIC 9(3).
       01 WRAP.
          05 W-TAG PIC X(2).
          05 INNER SAME AS REC-A.
       01 LEN-OUT PIC 99.
       PROCEDURE DIVISION.
           MOVE "ALPHA" TO A-NAME OF REC-A
           MOVE 42 TO A-NUM OF A-SUB OF REC-A
           MOVE "W:" TO W-TAG
           MOVE REC-A TO INNER
           DISPLAY WRAP
           MOVE "BRAVO" TO A-NAME OF INNER
           MOVE 7 TO A-NUM OF A-SUB OF INNER
           DISPLAY A-SUB OF INNER
           DISPLAY WRAP
           MOVE FUNCTION LENGTH(INNER) TO LEN-OUT
           DISPLAY LEN-OUT
           DISPLAY REC-A
           STOP RUN.
