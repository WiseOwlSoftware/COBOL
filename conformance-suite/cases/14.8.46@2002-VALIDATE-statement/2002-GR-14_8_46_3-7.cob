      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-7
      *> rules: [2002-GR-14.8.46.3-7, 2014-GR-14.9.46.3-7]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR7 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the program DISPLAYs OUT-X, an unedited
      *> numeric item (PIC 99). Its device form is the implementor's
      *> (14.9.11.4 GR1), so OUT-X must go through a numeric-edited
      *> item; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-X PIC 99 VALUE 0.
       01 OUT-E PIC Z9.
       01 TBL.
          05 ENT OCCURS 3 TIMES.
             10 X PIC 99 DESTINATION IS OUT-X.
       PROCEDURE DIVISION.
           MOVE 11 TO X(1)
           MOVE 22 TO X(2)
           MOVE 33 TO X(3)
           VALIDATE X(2)
           MOVE OUT-X TO OUT-E
           DISPLAY OUT-E
           VALIDATE X(3)
           MOVE OUT-X TO OUT-E
           DISPLAY OUT-E
           STOP RUN.
