      *>--- conformance-case
      *> id: before_reporting_changes_the_printed_item
      *> rules: [GR-14.9.49.4-9, 2014-GR-14.9.45.3-9,
      *>    2002-GR-14.8.45.3-9]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> output-file: {name: USEPRT.TXT, expected: before_reporting_changes_the_printed_item.txt}
      *> source-format: fixed
      *>---
      *> §2014:14.9.45.3 GR9 d): the procedure is performed "Before the
      *> processing of any LINE clauses defined for the report group and
      *> any printable items described in entries subordinate to them."
      *> The procedure of D1 changes N and W, the sources of its two
      *> printable items, so each line shows the values the procedure
      *> stored: 1A and 2B. Fails with 0- and 1A if the items of the line
      *> are evaluated before the procedure is performed.
      *> No PAGE clause: the two lines are the first two of the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEPRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "USEPRT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  W PIC X VALUE "-".
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE N.
           02  COLUMN 2 PIC X SOURCE W.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR SECTION.
           USE BEFORE REPORTING D1.
       BR-P.
           ADD 1 TO N.
           IF N = 1 MOVE "A" TO W ELSE MOVE "B" TO W END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
