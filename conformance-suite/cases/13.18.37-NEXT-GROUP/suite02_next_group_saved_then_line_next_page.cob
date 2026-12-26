      *>--- conformance-case
      *> id: suite02_next_group_saved_then_line_next_page
      *> rules: [GR-13.18.37.4-4, 2014-GR-13.18.37.3-4,
      *>    2002-GR-13.16.35.3-4, FMT-13.18.35.2,
      *>    2014-FMT-13.18.35.1,
      *>    2002-FMT-13.16.33.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.4 GR4 a) (§2014:13.18.37.3 GR4,
      *> §2002:13.16.35.3 GR4): the line number 5 of NEXT GROUP is
      *> not above line 6, on which A is printed, so it is saved.
      *> 2. "If the next body group begins with an absolute LINE
      *> clause with the NEXT PAGE phrase, a page advance takes
      *> place, the save location is moved to LINE-COUNTER and a
      *> new page fit test and subsequent processing take place as
      *> for an identical report group without the NEXT PAGE
      *> phrase."
      *> B is on line 7 of the next page, page 2, for 7 is beyond
      *> the saved 5. A is then on page 3, since line 6 is above
      *> line 7. C begins on line 4: the page advance goes to page
      *> 4, where the saved 5 makes the page fit test fail, and C
      *> is on line 4 of page 5. A compiler that does not use the
      *> saved line number with NEXT PAGE prints C on page 4.
      *> Z1 has no LINE clause, it is a dummy group. The rule causes
      *> "a page advance to take place just before any other
      *> non-dummy body group is printed" and the saved number "will
      *> affect the location of the next non-dummy body group": the
      *> GENERATE of Z1 leaves the page, and the FOOTING integer 17
      *> that A put in LINE-COUNTER. A compiler that spends the saved
      *> number on Z1 prints C on page 4 as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02NGP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02NGPR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-P PIC Z9.
       01  W-L PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 17.
       01  A1 TYPE DETAIL LINE 6 NEXT GROUP 5.
           03  COLUMN 1 PIC X VALUE "A".
       01  B1 TYPE DETAIL LINE 7 NEXT PAGE.
           03  COLUMN 1 PIC X VALUE "B".
       01  C1 TYPE DETAIL LINE 4 NEXT PAGE.
           03  COLUMN 1 PIC X VALUE "C".
       01  Z1 TYPE DETAIL.
           03  PIC Z9 SOURCE W-P.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE A1
           GENERATE Z1
           MOVE PAGE-COUNTER TO W-P
           MOVE LINE-COUNTER TO W-L
           DISPLAY "Z ON" W-P " " W-L
           GENERATE B1
           MOVE PAGE-COUNTER TO W-P
           MOVE LINE-COUNTER TO W-L
           DISPLAY "B ON" W-P W-L
           GENERATE A1
           GENERATE Z1
           MOVE PAGE-COUNTER TO W-P
           MOVE LINE-COUNTER TO W-L
           DISPLAY "Z ON" W-P " " W-L
           GENERATE C1
           MOVE PAGE-COUNTER TO W-P
           MOVE LINE-COUNTER TO W-L
           DISPLAY "C ON" W-P W-L
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
