      *>--- conformance-case
      *> id: GR-8_1_2-p13
      *> rules: [GR-8.1.2-p13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.1.2 (Character sets). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-01 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC PIC N.
       01 W  PIC 9(3).
       01 E0 PIC -99 USAGE NATIONAL.
       01 E1 PIC +99 USAGE NATIONAL.
       01 E2 PIC *99 USAGE NATIONAL.
       01 E3 PIC 9/9 USAGE NATIONAL.
       01 E4 PIC 9,999 USAGE NATIONAL.
       01 E5 PIC 9.9 USAGE NATIONAL.
       01 E7 PIC Z9 USAGE NATIONAL.
       01 E8 PIC 99DB USAGE NATIONAL.
       01 E9 PIC 99DB USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -5 TO E0.
           MOVE E0(1:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "MI=" W.
           MOVE 5 TO E1.
           MOVE E1(1:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "PL=" W.
           MOVE 5 TO E2.
           MOVE E2(1:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "AS=" W.
           MOVE 12 TO E3.
           MOVE E3(2:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "SL=" W.
           MOVE 1234 TO E4.
           MOVE E4(2:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "CM=" W.
           MOVE 1.5 TO E5.
           MOVE E5(2:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "PT=" W.
           MOVE FUNCTION ORD(NC) TO W.
           MOVE 5 TO E7.
           MOVE E7(1:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "ZS=" W.
           MOVE -12 TO E8.
           MOVE E8(3:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "DD=" W.
           MOVE -12 TO E9.
           MOVE E9(4:1) TO NC.
           MOVE FUNCTION ORD(NC) TO W.
           DISPLAY "DB=" W.
           STOP RUN.
