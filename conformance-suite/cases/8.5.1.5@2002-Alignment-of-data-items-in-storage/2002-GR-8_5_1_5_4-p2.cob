      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-p2
      *> rules: [2002-GR-8.5.1.5.4-p2]
      *> accept: [2002]
      *> requires: [2002-B.3-3]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.4 p2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: p2 says only that alignment 'may be
      *> facilitated' and extra machine operations 'might be required';
      *> it concerns efficiency, not results. The test also DISPLAYs
      *> unedited numerics; what the text leaves to the implementor,
      *> which this test does not show: p5: 'Each implementor who
      *> provides for special types of alignment shall specify the
      *> precise interpretations'. Placement and implicit FILLER of
      *> SYNCHRONIZED items, and any speed gain, are the implementor's;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A-BYTE PIC X.
          05 IDX PIC 9(4) USAGE BINARY SYNCHRONIZED.
          05 TOTAL PIC S9(8) USAGE BINARY SYNCHRONIZED.
       01 TBL.
          05 ELEM PIC 99 OCCURS 5 TIMES.
       01 DISP-TOTAL PIC Z(3)9.
       01 DISP-ELEM PIC Z9.
       PROCEDURE DIVISION.
           MOVE "X" TO A-BYTE
           MOVE "1020304050" TO TBL
           MOVE 0 TO TOTAL
           PERFORM VARYING IDX FROM 1 BY 1 UNTIL IDX > 5
              ADD ELEM (IDX) TO TOTAL
           END-PERFORM
           MOVE TOTAL TO DISP-TOTAL
           DISPLAY DISP-TOTAL
           MOVE 3 TO IDX
           MOVE ELEM (IDX) TO DISP-ELEM
           DISPLAY DISP-ELEM
           DISPLAY A-BYTE
           STOP RUN.
