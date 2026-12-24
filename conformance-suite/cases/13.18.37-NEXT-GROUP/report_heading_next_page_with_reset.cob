      *>--- conformance-case
      *> id: report_heading_next_page_with_reset
      *> rules: [GR-13.18.37.4-6, 2002-GR-13.16.35.3-6,
      *>    2014-GR-13.18.37.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.4 GR6: "Whether the current group is a report
      *> heading or a body group, this phrase ensures that PAGE-COUNTER
      *> will be one, effective from the start of the next page". Each
      *> report has a report heading on a page by itself (GR3c) and one
      *> detail. In A the heading has NEXT PAGE WITH RESET, so the page
      *> of the detail is number 1 again; in B it has no RESET, so that
      *> page is number 2.
      *> §2014:13.18.37.3 GR6 and §2002:13.16.35.3 GR6 are the same.
      *> Fails if RESET has no effect in a report heading, or if NEXT
      *> PAGE alone resets the counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RHRSET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRA ASSIGN TO "RHRSETA.TXT".
           SELECT PRB ASSIGN TO "RHRSETB.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRA REPORT IS A.
       FD  PRB REPORT IS B.
       WORKING-STORAGE SECTION.
       01  W-PC   PIC Z9.
       REPORT SECTION.
       RD  A PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3.
       01  TYPE REPORT HEADING LINE 1
           NEXT GROUP IS NEXT PAGE WITH RESET.
           03  COLUMN 1 PIC X VALUE "H".
       01  D-A TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       RD  B PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3.
       01  TYPE REPORT HEADING LINE 1 NEXT GROUP IS NEXT PAGE.
           03  COLUMN 1 PIC X VALUE "H".
       01  D-B TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRA PRB.
           INITIATE A B.
           GENERATE D-A.
           GENERATE D-B.
           MOVE PAGE-COUNTER OF A TO W-PC.
           DISPLAY "WITH RESET    " W-PC.
           MOVE PAGE-COUNTER OF B TO W-PC.
           DISPLAY "WITHOUT RESET " W-PC.
           TERMINATE A B.
           CLOSE PRA PRB.
           STOP RUN.
