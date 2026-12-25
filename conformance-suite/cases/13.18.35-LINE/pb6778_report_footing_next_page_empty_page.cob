      *>--- conformance-case
      *> id: pb6778_report_footing_next_page_empty_page
      *> rules: [GR-13.18.35.4-5, 2014-GR-13.18.39.3-4,
      *>    2014-GR-13.18.35.3-5, 2002-GR-13.16.33.3-5,
      *>    2002-GR-13.16.37.3-4, GR-13.18.39.4-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB6778 - a report footing whose first LINE clause has
      *> NEXT PAGE, when the current page holds no report group.
      *> §2023:13.18.35.4 GR5a (cite.py: OK; §2002:13.16.33.3 GR5a the
      *> same): "the first line is printed beginning on a new page",
      *> whatever the page holds, and a page advance increments
      *> PAGE-COUNTER (§2023:14.9.16.4 GR6d, cite.py: OK).
      *> §1985:XIII.3.10.10 GR3c (cite.py: OK) instead "directs that the
      *> report footing report group is presented on a page on which no
      *> other report group has been presented", and §1985:XIII.3.5.5
      *> GR5 (cite.py: OK) grows PAGE-COUNTER only "each time the report
      *> writer control system executes a page advance".
      *> DERIVATION. Each report is a summary report (GENERATE of the
      *> report name only; §1985:XIII.4.3.4 GR1, cite.py: OK), so no
      *> body group is ever presented. RF is LINE 3 ON NEXT PAGE.
      *>   RA: nothing is presented before the footing. COBOL-85: page 1
      *>   holds no report group, so the footing is presented on it:
      *>   PAGE-COUNTER 1, LINE-COUNTER 3. COBOL-2002 and later: the
      *>   advance is taken: PAGE-COUNTER 2, LINE-COUNTER 3.
      *>   RB: TERMINATE presents the page footing (LINE 8) on page 1
      *>   first (§1985:XIII.3.10.10 GR1a, cite.py: OK: "If a page
      *>   footing report group has been presented on the page to which
      *>   the report is currently positioned"), so page 1 holds another
      *>   report group and the footing advances at every edition:
      *>   PAGE-COUNTER 2, LINE-COUNTER 3.
      *>   RC: the report heading is NEXT GROUP NEXT PAGE, alone on page 1
      *>   (§1985:XIII.3.10.6 GR4c, §2023:13.18.37.4 GR3c, cite.py: OK),
      *>   and page 2 holds nothing. COBOL-85: the footing is presented on
      *>   page 2: PAGE-COUNTER 2. COBOL-2002 and later: it begins a new
      *>   page, page 3: PAGE-COUNTER 3. LINE-COUNTER 3 at every edition.
      *> Each leg can fail: an advance at COBOL-85 makes RA's PAGE-COUNTER
      *> 2 and RC's 3; a missing advance from 2002 on makes them 1 and
      *> 2; RB fails at any edition that keeps the footing beside the
      *> page footing (PAGE-COUNTER 1, LINE-COUNTER 8 or above).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6778RF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "PB6778A.TXT".
           SELECT FB ASSIGN TO "PB6778B.TXT".
           SELECT FC ASSIGN TO "PB6778C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA REPORT IS RA.
       FD  FB REPORT IS RB.
       FD  FC REPORT IS RC.
       WORKING-STORAGE SECTION.
       01  WS-PC   PIC Z9.
       01  WS-LC   PIC Z9.
       REPORT SECTION.
       RD  RA CONTROL IS FINAL
                PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 6 FOOTING 7.
       01  DA TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DA".
       01  TYPE REPORT FOOTING LINE 3 ON NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RFA".
       RD  RB CONTROL IS FINAL
                PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 6 FOOTING 7.
       01  DB TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DB".
       01  TYPE PAGE FOOTING LINE 8.
           02  COLUMN 1 PIC XXX VALUE "PFB".
       01  TYPE REPORT FOOTING LINE 3 ON NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RFB".
       RD  RC CONTROL IS FINAL
                PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 6 FOOTING 7.
       01  TYPE REPORT HEADING LINE 1 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RHC".
       01  DC TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DC".
       01  TYPE REPORT FOOTING LINE 3 ON NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RFC".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FA FB FC.
           INITIATE RA RB RC.
           GENERATE RA. GENERATE RB. GENERATE RC.
           TERMINATE RA RB RC.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           DISPLAY "RA PC " WS-PC " LC " WS-LC.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           DISPLAY "RB PC " WS-PC " LC " WS-LC.
           MOVE PAGE-COUNTER OF RC TO WS-PC.
           MOVE LINE-COUNTER OF RC TO WS-LC.
           DISPLAY "RC PC " WS-PC " LC " WS-LC.
           CLOSE FA FB FC.
           STOP RUN.
