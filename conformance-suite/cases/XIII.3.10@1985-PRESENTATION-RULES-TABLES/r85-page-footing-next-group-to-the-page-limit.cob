      *>--- conformance-case
      *> id: r85-page-footing-next-group-to-the-page-limit
      *> rules: [1985-GR-XIII.3.10.9-4, 1985-GR-XIII.3.10.9-5]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.9 GR4 b: "The sum of the NEXT GROUP integer and
      *> the line number on which the final print line of the page
      *> footing report group is presented must not be greater than the
      *> line number specified by integer-1 of the PAGE clause." The page
      *> footing is on line 16, its NEXT GROUP is PLUS 4 and the page
      *> limit is 20: the sum is the limit and is accepted.
      *> GR5 b: that sum is the final LINE-COUNTER setting, 20 after the
      *> TERMINATE statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7EPFL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7EPFL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  PG   PIC 9.
       01  PG-X REDEFINES PG PIC X.
       01  LN   PIC 99.
       01  LN-X REDEFINES LN PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5
               LAST DETAIL 12 FOOTING 15.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  PF-1 TYPE PF LINE 16 NEXT GROUP PLUS 4.
           02  COLUMN 1 PIC X VALUE "P".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           MOVE PAGE-COUNTER TO PG.
           MOVE LINE-COUNTER TO LN.
           DISPLAY "END PAGE " PG-X " LINE " LN-X.
           CLOSE PRT.
           STOP RUN.
