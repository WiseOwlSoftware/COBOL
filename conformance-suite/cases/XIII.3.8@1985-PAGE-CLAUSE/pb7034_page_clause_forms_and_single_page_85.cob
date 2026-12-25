      *>--- conformance-case
      *> id: pb7034_page_clause_forms_and_single_page_85
      *> rules: [1985-FMT-XIII.3.8.2, 1985-SR-XIII.3.8.3-2,
      *>     1985-SR-XIII.3.8.3-9, 1985-GR-XIII.3.8.4-3,
      *>    2014-GR-13.18.39.3-2, 2014-FMT-13.14.1,
      *>    2014-GR-13.18.35.3-4]
      *> accept: [85, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.8.3 SR2 - integer-1 of PAGE has three digits at
      *> most (999); SR9 - every group of each report presents on one
      *> page; the PAGE clause written with LIMIT IS and LINES (R1),
      *> with LIMITS ARE, LINE and out-of-sequence phrases (R2), with
      *> neither phrase (R3) and omitted (R4) in clause XIII.3.8.2;
      *> clause XIII.3.8.4 GR3 - without a PAGE clause the report is
      *> one page of indefinite length.
      *> DERIVATION. INITIATE sets PAGE-COUNTER 1 and LINE-COUNTER 0
      *> for every report (clause XIII.3.5.5 GR4, clause XIII.3.5.6
      *> GR4). R1: PAGE LIMIT 999 gives the implicit HEADING 1, FIRST
      *> DETAIL 1, LAST DETAIL and FOOTING 999 (clause XIII.3.8.4
      *> GR2c). GENERATE D1: LINE-COUNTER 0 is below FIRST DETAIL 1,
      *> so the line is line 1 (clause XIII.3.10.8 GR4b), LINE-COUNTER
      *> 1, no page advance. R2: FIRST DETAIL 2, so the first line is
      *> 2 (GR4b) and LINE-COUNTER 2. R3: PAGE 30, first detail 1:
      *> LINE-COUNTER 1. R4 has no PAGE clause: the report is one
      *> page, no fit test and no limits, so 120 relative groups reach
      *> LINE-COUNTER 120 (each LINE PLUS 1, clause XIII.3.10.8 GR4d
      *> and GR6d) with PAGE-COUNTER still 1 (clause XIII.3.8.4 GR3).
      *> TERMINATE of the four reports has no control footing and
      *> nothing to print.
      *> Fails to translate if a PAGE form or the 999 limit is
      *> refused; or with a page advance, another counter, or the
      *> count not reaching 120.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034J.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2 R3 R4.
       WORKING-STORAGE SECTION.
       01  WS-I    PIC 999   VALUE 0.
       01  WS-PC   PIC 9     VALUE 0.
       01  WS-PC-X PIC X.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 999 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "1".
       RD  R2 PAGE LIMITS ARE 40 LINE FIRST DETAIL 2 HEADING 1.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "2".
       RD  R3 PAGE 30.
       01  D3 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "3".
       RD  R4.
       01  D4 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "4".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1 R2 R3 R4.
           GENERATE D1.
           MOVE PAGE-COUNTER OF R1 TO WS-PC.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           PERFORM SHOW-R1.
           GENERATE D2.
           MOVE PAGE-COUNTER OF R2 TO WS-PC.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           PERFORM SHOW-R2.
           GENERATE D3.
           MOVE PAGE-COUNTER OF R3 TO WS-PC.
           MOVE LINE-COUNTER OF R3 TO WS-LC.
           PERFORM SHOW-R3.
           PERFORM 120 TIMES
               GENERATE D4
           END-PERFORM.
           MOVE PAGE-COUNTER OF R4 TO WS-PC.
           MOVE LINE-COUNTER OF R4 TO WS-LC.
           PERFORM SHOW-R4.
           TERMINATE R1 R2 R3 R4.
           CLOSE PRT.
           STOP RUN.
       SHOW-R1.
           MOVE WS-PC TO WS-PC-X.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "R1 PC " WS-PC-X " LC " WS-LC-E.
       SHOW-R2.
           MOVE WS-PC TO WS-PC-X.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "R2 PC " WS-PC-X " LC " WS-LC-E.
       SHOW-R3.
           MOVE WS-PC TO WS-PC-X.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "R3 PC " WS-PC-X " LC " WS-LC-E.
       SHOW-R4.
           MOVE WS-PC TO WS-PC-X.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "R4 PC " WS-PC-X " LC " WS-LC-E.
