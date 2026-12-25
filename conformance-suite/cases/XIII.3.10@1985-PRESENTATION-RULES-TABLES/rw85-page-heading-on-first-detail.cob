      *>--- conformance-case
      *> id: rw85-page-heading-on-first-detail
      *> rules: [1985-GR-XIII.3.10.7-2, 1985-GR-XIII.3.8.4-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the integers of the PAGE clause, the LINE NUMBER
      *>    clauses and the NEXT GROUP clauses are in the source"}
      *> control: rw85-headings-within-the-limits-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.7 GR2: the last line on which a page heading
      *> can be presented is "obtained by subtracting one from the
      *> value of integer-3 of the FIRST DETAIL phrase", here 7
      *> (§1985:XIII.3.8.4 GR1 c.). The page heading is on line 8.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RB02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RB02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH.
           02  LINE 2.
               03  COLUMN 1 PIC XX VALUE "RH".
       01  TYPE PH.
<<         02  LINE 8.
               03  COLUMN 1 PIC XX VALUE "PH".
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
