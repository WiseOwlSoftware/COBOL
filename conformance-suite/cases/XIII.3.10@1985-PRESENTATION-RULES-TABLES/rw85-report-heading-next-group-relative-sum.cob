      *>--- conformance-case
      *> id: rw85-report-heading-next-group-relative-sum
      *> rules: [1985-GR-XIII.3.10.6-4]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the integers of the PAGE clause, the LINE NUMBER
      *>    clauses and the NEXT GROUP clauses are in the source"}
      *> control: rw85-report-heading-next-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.6 GR4 b.: "The sum of the NEXT GROUP integer
      *> and the line number on which the final print line of the
      *> report heading report group is presented must be less than the
      *> value of integer-3 of the FIRST DETAIL phrase of the PAGE
      *> clause." The heading is on lines 2 and 3. The sum is 3 + 5 = 8,
      *> and FIRST DETAIL is 8. Fails if the integer is added to the
      *> first line of the heading: 2 + 5 is less than 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RA03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RA03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH
<<         NEXT GROUP PLUS 5.
           02  LINE 2.
               03  COLUMN 1 PIC XX VALUE "RH".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC XX VALUE "R2".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
