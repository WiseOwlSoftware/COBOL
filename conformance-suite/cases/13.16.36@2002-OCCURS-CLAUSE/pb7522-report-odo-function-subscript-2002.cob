      *>--- conformance-case
      *> id: pb7522-report-odo-function-subscript-2002
      *> rules: [2002-SR-13.16.36.2-2, 2002-GR-13.16.36.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the clause's subscript is written as a
      *> function-identifier, FUNCTION MOD (V, 10), where the source
      *> test writes V. A subscript is an arithmetic expression
      *> (§2002:8.4.1.2.1), and an arithmetic expression may be an
      *> identifier referencing a numeric data item (§2002:8.8.1 p1),
      *> which a numeric function-identifier is. The subscript is
      *> evaluated where the clause identifies its operand, each time,
      *> as the data-name V was: V holds one digit, so MOD (V, 10) is V
      *> and every line below is the source test's.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:8.8.1 p1
      *>
      *> kb/Work PB7522 - a report entry's OCCURS DEPENDING ON object takes
      *> a subscript of any form (§2002:13.16.36.2 SR2) and is read each
      *> time the group is presented (§2002:13.16.36.3 GR13).
      *> Derived, WS-N(1)=3, WS-N(2)=1: the first two GENERATEs with I=1
      *> print three lines each (the second advances LINE-COUNTER by 3);
      *> after MOVE 2 TO I the third prints one line (advance 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522RO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "pb7522-report-odo-2002.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NS.
           05 WS-N PIC 9 OCCURS 2.
       01  I     PIC 9 VALUE 1.
       01  WS-L1 PIC 999.
       01  WS-L2 PIC 999.
       01  WS-L3 PIC 999.
       01  WS-D  PIC 999.
       01  WS-E  PIC ZZ9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT 60 LINES
           HEADING 1
           FIRST DETAIL 1
           LAST DETAIL 58.
       01  DET TYPE DETAIL.
           05  LINE PLUS 1 OCCURS 1 TO 5 TIMES
               DEPENDING ON WS-N (FUNCTION MOD (I, 10)).
               10  COLUMN 1 PIC X(3) VALUE "ROW".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO WS-N (1)
           MOVE 1 TO WS-N (2)
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L1
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L2
           MOVE 2 TO I
           GENERATE DET
           MOVE LINE-COUNTER OF RPT TO WS-L3
           TERMINATE RPT
           CLOSE RPT-FILE
           SUBTRACT WS-L1 FROM WS-L2 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           SUBTRACT WS-L2 FROM WS-L3 GIVING WS-D
           MOVE WS-D TO WS-E
           DISPLAY WS-E
           STOP RUN.
