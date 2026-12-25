      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-4
      *> rules: [2002-GR-14.8.19.3-4, 2014-GR-14.9.19.3-4,
      *>    2002-GR-14.8.19.3-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.19.3 GR4 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.16.58.2 SR13: USAGE ... POINTER ... may be specified only
      *> for an elementary data item with level 1 or subordinate to a
      *> type declaration that includes the STRONG phrase; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TARGET-ITEM PIC X(4) VALUE "ABCD".
       01 E-NUM PIC -(3)9.
       01 W-PTR USAGE POINTER.
       01 GRP.
          05 G-ALPHA PIC X(3).
          05 G-NUM PIC 9(3).
       PROCEDURE DIVISION.
           MOVE "XYZ" TO G-ALPHA
           MOVE 123 TO G-NUM
           SET W-PTR TO ADDRESS OF TARGET-ITEM
           INITIALIZE W-PTR GRP
           IF W-PTR = NULL
               DISPLAY "PTR NULL"
           ELSE
               DISPLAY "PTR NOT NULL"
           END-IF
           DISPLAY "[" G-ALPHA "]"
           MOVE G-NUM TO E-NUM
           DISPLAY "[" E-NUM "]"
           STOP RUN.
