      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-13
      *> rules: [2002-GR-13.16.36.3-13, 2014-GR-13.18.38.3-13,
      *>    GR-13.18.38.4-13]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.3 GR13 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR13: with data-name-1 in integer-1 to (integer-2 - 1) the
      *> OCCURS acts with integer-2 equal to its value, so 3 then 1
      *> lines; but DISPLAY WS-D shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The third line: WS-N is 4 when GENERATE DET2 starts, and the
      *> USE BEFORE REPORTING procedure of DET2 moves 2 to it. That
      *> procedure runs "Before the processing of any LINE clauses
      *> defined for the report group" (§2002:14.8.45.3 GR9 d)), and
      *> the value of WS-N "is evaluated just before the processing for
      *> the first LINE clause of the report group" (GR13), so DET2 has
      *> 2 lines. A compiler that reads WS-N when GENERATE starts
      *> prints 4.
      *> DET3 has OCCURS 2 TO 5. WS-N is 1, 2 and 4: 1 is "not in the
      *> range integer-1 to (integer-2 - 1)", so the group is processed
      *> without the TO and DEPENDING phrases and has 5 lines; 2, the
      *> least value of the range, gives 2 lines, and 4 gives 4. A
      *> compiler that takes the range from 1 prints 1 for the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCDEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "OCCDEP.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N  PIC 9 VALUE 3.
       01  WS-L1 PIC 999.
       01  WS-L2 PIC 999.
       01  WS-L3 PIC 999.
       01  WS-L4 PIC 999.
       01  WS-L5 PIC 999.
       01  WS-L6 PIC 999.
       01  WS-L7 PIC 999.
       01  WS-D  PIC 999.
       01  WS-E  PIC ZZ9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 60 LINES
           HEADING 1
           FIRST DETAIL 1
           LAST DETAIL 58.
       01  DET TYPE DETAIL.
           05  LINE PLUS 1 OCCURS 1 TO 5 TIMES DEPENDING ON WS-N.
               10  COLUMN 1 PIC X(3) VALUE "ROW".
       01  DET2 TYPE DETAIL.
           05  LINE PLUS 1 OCCURS 1 TO 5 TIMES DEPENDING ON WS-N.
               10  COLUMN 1 PIC X(3) VALUE "TWO".
       01  DET3 TYPE DETAIL.
           05  LINE PLUS 1 OCCURS 2 TO 5 TIMES DEPENDING ON WS-N.
               10  COLUMN 1 PIC X(3) VALUE "THR".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-DET2 SECTION.
           USE BEFORE REPORTING DET2.
       D-DET2-P.
           MOVE 2 TO WS-N.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L1
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L2
           MOVE 1 TO WS-N
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L3
           MOVE 4 TO WS-N
           GENERATE DET2
           MOVE LINE-COUNTER OF RPT TO WS-L4
           MOVE 1 TO WS-N
           GENERATE DET3
           MOVE LINE-COUNTER OF RPT TO WS-L5
           MOVE 2 TO WS-N
           GENERATE DET3
           MOVE LINE-COUNTER OF RPT TO WS-L6
           MOVE 4 TO WS-N
           GENERATE DET3
           MOVE LINE-COUNTER OF RPT TO WS-L7
           TERMINATE RPT
           CLOSE RPT-FILE
           SUBTRACT WS-L1 FROM WS-L2 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           SUBTRACT WS-L2 FROM WS-L3 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           SUBTRACT WS-L3 FROM WS-L4 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           SUBTRACT WS-L4 FROM WS-L5 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           SUBTRACT WS-L5 FROM WS-L6 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           SUBTRACT WS-L6 FROM WS-L7 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           STOP RUN.
