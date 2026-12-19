      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-6
      *> rules: [2002-GR-14.8.4.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR6 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Format 3 is CALL literal-1 AS NESTED USING …; the test omits
      *> the required AS, and it DISPLAYs the unedited numeric WS-NUM,
      *> which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 99 VALUE 2.
       01 WS-OUT PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" AS NESTED USING WS-NUM
           END-CALL
           MOVE WS-NUM TO WS-OUT
           DISPLAY "NUM=" WS-OUT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 99.
       PROCEDURE DIVISION USING LK-NUM.
           DISPLAY "IN SUBPROG"
           ADD 13 TO LK-NUM
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
