      *>--- conformance-case
      *> id: suite02_next_page_with_reset
      *> rules: [GR-13.18.37.4-6, 2014-GR-13.18.37.3-6,
      *>    2002-GR-13.16.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.4 GR6 (§2014:13.18.37.3 GR6,
      *> §2002:13.16.35.3 GR6): with WITH RESET, PAGE-COUNTER "is
      *> set to 1 (one) immediately after the page feed caused by
      *> the next page advance, chronologically between the
      *> printing of any page footing and the printing of any page
      *> heading."
      *> D1 ends its page without the phrase and D2 with it. The
      *> page footing after D2 thus still has page 2, and the page
      *> heading that follows has page 1. A compiler that resets
      *> the counter when it prints D2 has FOOTING 1 there, one
      *> that resets it after the heading has HEADING 3, and one
      *> that ignores the phrase has HEADING 3 and FOOTING 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02NPR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02NPRR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-P PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 10 FOOTING 12.
       01  PH1 TYPE PAGE HEADING LINE 1.
           03  COLUMN 1 PIC X VALUE "H".
       01  D1 TYPE DETAIL LINE PLUS 1 NEXT GROUP NEXT PAGE.
           03  COLUMN 1 PIC X VALUE "D".
       01  D2 TYPE DETAIL LINE PLUS 1
           NEXT GROUP NEXT PAGE WITH RESET.
           03  COLUMN 1 PIC X VALUE "E".
       01  PF1 TYPE PAGE FOOTING LINE 14.
           03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-PH SECTION.
           USE BEFORE REPORTING PH1.
       U-PH-P.
           MOVE PAGE-COUNTER TO W-P
           DISPLAY "HEADING" W-P.
       U-PF SECTION.
           USE BEFORE REPORTING PF1.
       U-PF-P.
           MOVE PAGE-COUNTER TO W-P
           DISPLAY "FOOTING" W-P.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           GENERATE D2
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
