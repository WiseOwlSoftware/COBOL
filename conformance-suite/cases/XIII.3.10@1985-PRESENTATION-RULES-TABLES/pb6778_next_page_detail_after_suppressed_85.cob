      *>--- conformance-case
      *> id: pb6778_next_page_detail_after_suppressed_85
      *> rules: [1985-GR-XIII.3.10.8-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB6778 (the body-group sibling of its report-footing
      *> rule) - an NP detail after the first detail was SUPPRESSed.
      *> §1985:XIII.3.10.8 GR3c (cite.py: OK): the RWCS advances only
      *> "If a body group has been presented on the page to which the
      *> report is currently positioned"; otherwise, with no saved next
      *> group integer, "If saved next group integer was not so set, the
      *> body group shall be presented on the page to which the report is
      *> currently positioned". §1985:XIII.4.6.4 GR3 (cite.py: OK): a
      *> SUPPRESS inhibits "The presentation of the print lines of the
      *> report group", so the suppressed D1 presents nothing.
      *> DERIVATION. PAGE LIMIT 12, HEADING 1, FIRST DETAIL 3, LAST
      *> DETAIL 10, FOOTING 11. GENERATE D1: its USE BEFORE REPORTING
      *> procedure SUPPRESSes it, page 1 stays empty, LINE-COUNTER 0.
      *> GENERATE D2 (LINE 4 ON NEXT PAGE): no body group is on page 1
      *> and no saved integer is set, so D2 is presented on page 1, line
      *> 4. TERMINATE presents nothing else. PAGE-COUNTER 1,
      *> LINE-COUNTER 4. The leg fails if the suppressed group counts as
      *> a presented body group (PAGE-COUNTER 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6778SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB6778SD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RN.
       WORKING-STORAGE SECTION.
       01  WS-PC   PIC Z9.
       01  WS-LC   PIC Z9.
       REPORT SECTION.
       RD  RN PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 10 FOOTING 11.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "D1".
       01  D2 TYPE DETAIL LINE 4 ON NEXT PAGE.
           02  COLUMN 1 PIC XX VALUE "D2".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUP SECTION.
           USE BEFORE REPORTING D1.
       SUP-P.
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RN.
           GENERATE D1.
           GENERATE D2.
           TERMINATE RN.
           MOVE PAGE-COUNTER OF RN TO WS-PC.
           MOVE LINE-COUNTER OF RN TO WS-LC.
           DISPLAY "PC " WS-PC " LC " WS-LC.
           CLOSE PRT.
           STOP RUN.
