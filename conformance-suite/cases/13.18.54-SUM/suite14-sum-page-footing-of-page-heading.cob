      *>--- conformance-case
      *> id: suite14-sum-page-footing-of-page-heading
      *> rules: [SR-13.18.54.3-4, 2014-SR-13.18.54.2-4,
      *>    2002-SR-13.16.52.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_sum_of_other_group_types
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.54.2 SR4: "only the following combinations of
      *> report types of each report group are permitted"
      *> §2014:13.18.54.2 SR4: "The current report group may be a page
      *> footing and data-name-1 may be defined in any body group."
      *> The page footing sums an item of the page heading, which is no
      *> body group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUVUT44.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "WUVUT44R".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 7 FOOTING 8.
       01  TYPE PH LINE 1.
           05  DA COLUMN 1 PIC 99 SOURCE WS-A.
       01  D1 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
       01  TYPE PF LINE 9.
<<         05  COLUMN 3 PIC 999 SUM DA.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
