      *>--- conformance-case
      *> id: columns_in_groups_under_different_present_when
      *> rules: [2002-SR-13.16.14.2-7, 2014-SR-13.18.14.2-7,
      *>    SR-13.18.14.3-7, 2002-SR-13.16.14.2-8,
      *>    2014-SR-13.18.14.2-8, SR-13.18.14.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR7 (§2014:13.18.14.2, §2002:13.16.14.2):
      *> absolute items that are "not in increasing numerical order
      *> shall be subject to a different PRESENT WHEN clause"; SR8 a):
      *> "If any two or more items overlap each other, they shall each
      *> be subject to a different PRESENT WHEN clause." An item is
      *> subject to the clause of the group entry above it too. In the
      *> first line column 20 stands before column 10, in the second
      *> one the columns 1-5 and 3-7 overlap, and each item stands in a
      *> group with a PRESENT WHEN clause of its own. The first body
      *> group begins on the FIRST DETAIL line, 1, and has two lines:
      *> LINE-COUNTER is 2 after it and 4 after the next. Fails if only
      *> a clause in the item's own entry counts, so that the program
      *> is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLGRPPW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "colgrppw.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  PRESENT WHEN K = 1.
                   07  COLUMN 20 PIC X(3) VALUE "AAA".
               05  PRESENT WHEN K = 2.
                   07  COLUMN 10 PIC X(3) VALUE "BBB".
           03  LINE PLUS 1.
               05  PRESENT WHEN K = 1.
                   07  COLUMN 1 PIC X(5) VALUE "CCCCC".
               05  PRESENT WHEN K = 2.
                   07  COLUMN 3 PIC X(5) VALUE "DDDDD".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           PERFORM 2 TIMES
               ADD 1 TO K
               GENERATE D1
               MOVE LINE-COUNTER TO L-E
               DISPLAY "LINE " L-E
           END-PERFORM.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
