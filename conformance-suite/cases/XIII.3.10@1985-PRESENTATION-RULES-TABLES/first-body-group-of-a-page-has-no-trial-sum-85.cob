      *>--- conformance-case
      *> id: first-body-group-of-a-page-has-no-trial-sum-85
      *> rules: [1985-GR-XIII.3.10.8-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.8 GR3b: "If a body group has been presented on
      *> the page to which the report is currently positioned, the RWCS
      *> computes a trial sum"; when none has been presented there and
      *> no saved next group integer was set, "the body group shall be
      *> presented on the page to which the report is currently
      *> positioned." The page heading is on line 3, the detail has
      *> LINE PLUS 8 and its lower limit is line 10. At the first
      *> GENERATE no body group is on page 1, so the detail is
      *> presented there though 3 + 8 is past line 10, on line 4 (GR4b,
      *> FIRST DETAIL). At the second a body group is on the page and 4
      *> + 8 = 12 is past line 10: page 2, line 4. A compiler that
      *> computes the trial sum for each group advances the page at the
      *> first GENERATE too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOTRIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "NOTRIAL.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R.
       WORKING-STORAGE SECTION.
       01  PC-E PIC Z9.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  R PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 10 FOOTING 12.
       01  TYPE IS PAGE HEADING LINE 3.
           05  COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DTL TYPE IS DETAIL LINE PLUS 8.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT RPTF.
           INITIATE R.
           GENERATE DTL.
           PERFORM SHOW-P.
           GENERATE DTL.
           PERFORM SHOW-P.
           TERMINATE R.
           CLOSE RPTF.
           STOP RUN.
       SHOW-P.
           MOVE PAGE-COUNTER TO PC-E.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "PAGE" PC-E " LINE" LC-E.
