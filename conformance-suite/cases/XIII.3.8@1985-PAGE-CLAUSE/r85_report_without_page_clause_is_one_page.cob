      *>--- conformance-case
      *> id: r85_report_without_page_clause_is_one_page
      *> rules: [1985-GR-XIII.3.8.4-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.4 GR3: "If the PAGE clause is omitted, the
      *> report consists of a single page of indefinite length."
      *> The report writes 150 detail lines, more than any usual page.
      *> PAGE-COUNTER is 1 after INITIATE and is raised only by a page
      *> advance, so it stays 1; LINE-COUNTER is set to zero by
      *> INITIATE and by a page advance alone, so it reaches 150.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "own85rp".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS R.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3).
       REPORT SECTION.
       RD  R.
       01  D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 9(3) SOURCE N.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT RPF.
           INITIATE R.
           PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 150.
           IF PAGE-COUNTER = 1 AND LINE-COUNTER = 150
               DISPLAY "ONE PAGE OF 150 LINES"
           ELSE DISPLAY "THE REPORT WAS DIVIDED".
           TERMINATE R.
           CLOSE RPF.
           STOP RUN.
       P1.
           GENERATE D.
           IF PAGE-COUNTER NOT = 1 DISPLAY "PAGE ADVANCE".
