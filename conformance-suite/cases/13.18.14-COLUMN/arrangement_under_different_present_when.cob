      *>--- conformance-case
      *> id: arrangement_under_different_present_when
      *> rules: [SR-13.18.14.3-7, SR-13.18.14.3-8, SR-13.15.3-16,
      *>    2002-SR-13.16.14.2-7, 2002-SR-13.16.14.2-8,
      *>    2002-SR-13.13.2-16, 2014-SR-13.18.14.2-7,
      *>    2014-SR-13.18.14.2-8, 2014-SR-13.15.2-16,
      *>    2002-GR-13.16.39.3-3, 2014-GR-13.18.14.3-4,
      *>    GR-13.18.14.4-4, GR-14.6.13.1.6-T13.118,
      *>    2014-GR-14.6.12.1.5-T14.93, 2002-GR-14.5.12.1.5-T14.82,
      *>    2014-GR-13.18.41.3-3, GR-13.18.41.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR7: "Within a given report line, any two or
      *> more absolute items defined using column numbers that are not
      *> in increasing numerical order shall be subject to a different
      *> PRESENT WHEN clause." AAA in column 20 stands before BBB in
      *> column 10, each with its own clause.
      *> SR8a: "If any two or more items overlap each other, they shall
      *> each be subject to a different PRESENT WHEN clause." CCC
      *> overlaps BBB and has its own. SR8b and c: an absolute item and
      *> a set of relative items end in column 30, the page width, and
      *> none passes it.
      *> §2014:13.15.2 SR16: "Condition-1 shall not reference any sum
      *> counter, LINE-COUNTER, PAGE-COUNTER, or other report section
      *> data item." Each condition here tests a working-storage item.
      *> The program shows that the lines are printed, by LINE-COUNTER,
      *> and that no exception condition exists. The first detail line
      *> is line 1. With W-A = 1 the detail has the lines PLUS 1, PLUS
      *> 2 and PLUS 1: 1, 3, 4. With W-A = 0 its first line is absent:
      *> 6, 7. With W-A = 1 and CCC in place of BBB: 8, 10, 11.
      *> In the third line F ends in column 15 and G begins in column
      *> 16: they touch and do not overlap (the condition "Overlapping
      *> report items", Table 13 of §2023:14.6.13.1.6).
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLARRAN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colarran.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W-A    PIC 9 VALUE 1.
       01  W-B    PIC 9 VALUE 1.
       01  W-C    PIC 9 VALUE 0.
       01  W-NAME PIC X(7).
       01  W-EC   PIC X(31).
       01  W-LINE PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 60 LINES 30 COLUMNS.
       01  DE-1 TYPE DETAIL.
           03  LINE PLUS 1 PRESENT WHEN W-A = 1.
               05  COLUMN 20 PIC X(3) VALUE "AAA"
                   PRESENT WHEN W-A NOT = 0.
               05  COLUMN 10 PIC X(3) VALUE "BBB"
                   PRESENT WHEN W-B = 1.
               05  COLUMN 1 PIC X(12) VALUE "CCCCCCCCCCCC"
                   PRESENT WHEN W-C = 1.
           03  LINE PLUS 2.
               05  COLUMN 1 PIC X(3) VALUE "DDD".
               05  COLUMN 26 PIC X(5) VALUE "EEEEE".
           03  LINE PLUS 1.
               05  COLUMN PLUS 1 PIC X(15) VALUE ALL "F".
               05  COLUMN PLUS 1 PIC X(15) VALUE ALL "G".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           MOVE "A AND B" TO W-NAME
           GENERATE DE-1
           PERFORM SHOW-P
           MOVE "NO A" TO W-NAME
           MOVE 0 TO W-A
           GENERATE DE-1
           PERFORM SHOW-P
           MOVE "C" TO W-NAME
           MOVE 1 TO W-A
           MOVE 0 TO W-B
           MOVE 1 TO W-C
           GENERATE DE-1
           PERFORM SHOW-P
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
       SHOW-P.
           MOVE LINE-COUNTER TO W-LINE
           MOVE FUNCTION EXCEPTION-STATUS TO W-EC
           IF W-EC = SPACES
               MOVE "NONE" TO W-EC
           END-IF
           DISPLAY W-NAME " LINE " W-LINE " [" W-EC "]"
           SET LAST EXCEPTION TO OFF.
