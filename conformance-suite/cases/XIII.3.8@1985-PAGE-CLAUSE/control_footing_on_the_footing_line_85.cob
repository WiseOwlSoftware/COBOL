      *>--- conformance-case
      *> id: control_footing_on_the_footing_line_85
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.8-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.8 GR2: "The last line number on which a
      *> control footing report group can be presented is the line
      *> number specified by the FOOTING phrase of the PAGE clause."
      *> The control footing has the absolute LINE 15 and FOOTING is
      *> 15.
      *> DERIVATION. The detail is on line 5, the FIRST DETAIL line.
      *> LINE-COUNTER is then less than 15, so the control footing is
      *> presented on the same page (GR3 a), on line 15 (GR4 a), which
      *> is the final LINE-COUNTER setting; PAGE-COUNTER is still 1.
      *> Fails if a line equal to FOOTING is refused or moved to the
      *> next page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022K.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA PIC X VALUE "1".
       01  WS-E PIC ZZ9.
       REPORT SECTION.
       RD  R1 CONTROL IS KA PAGE LIMIT 20 LINES HEADING 2
               FIRST DETAIL 5 LAST DETAIL 12 FOOTING 15.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  CF-1 TYPE CF KA.
           02  LINE 15 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO WS-E.
           DISPLAY "DETAIL LINE  " WS-E.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-E.
           DISPLAY "FOOTING LINE " WS-E.
           MOVE PAGE-COUNTER TO WS-E.
           DISPLAY "PAGE " WS-E.
           CLOSE PRT.
           STOP RUN.
