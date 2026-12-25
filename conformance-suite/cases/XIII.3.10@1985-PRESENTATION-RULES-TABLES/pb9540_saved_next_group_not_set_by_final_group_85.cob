      *>--- conformance-case
      *> id: pb9540_saved_next_group_not_set_by_final_group_85
      *> rules: [1985-GR-XIII.3.10.8-3, 1985-GR-XIII.3.16.4-4,
      *>    1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB9540 - which body group a saved NEXT GROUP integer
      *> places. §1985:XIII.3.10.8 GR3a, GR3b and GR3c each ask, on a page
      *> with no body group, "whether the saved next group integer location
      *> was set when the final body group was presented on the preceding
      *> page", and "If saved next group integer was not so set, the body
      *> group shall be presented on the page to which the report is
      *> currently positioned". §1985:XIII.3.16.4 GR4: "The NEXT GROUP
      *> clause of a body group refers to the next body group to be
      *> presented". A group that fits on the page after the one that saved
      *> is the final body group of the page, and the integer has no effect
      *> on the page after it.
      *> DERIVATION. In every report FIRST DETAIL is 3, LAST DETAIL and
      *> FOOTING are 12, and A is LINE PLUS 1 NEXT GROUP 8. The first group
      *> begins on 3. The last A of page 1 is on 9: 8 is not above 9, so 8
      *> is saved and LINE-COUNTER is FOOTING, 12 (GR6a). A group of LINE
      *> PLUS 0 then fits (12 + 0 is not greater than 12), on line 12.
      *>   R1, GR3b. TERMINATE: the footing of J1 on 12. Its NEXT GROUP 5
      *>     saves nothing, for K1 is the highest level (GR6a, first
      *>     paragraph). The footing of K1, 12 + 1, advances the page and is
      *>     on FIRST DETAIL (GR4b): page 2 line 3. Placed after the saved
      *>     8 it would be on 9, after a saved 5 on 6.
      *>   R2, GR3a. The heading of K2 on 12, then B, LINE 5: page 2 line 5.
      *>     With 8 in LINE-COUNTER a second page advance puts it on page 3.
      *>   R3, GR3c. The footing of K3 on 12 with NEXT GROUP PLUS 1, which
      *>     saves nothing (GR6b), then C, LINE 5 NEXT PAGE: page 2 line 5,
      *>     and page 3 if 8 were moved into LINE-COUNTER.
      *>   R4, the final body group sets it: the footing of K4 on 12 saves
      *>     its own 10. D, LINE PLUS 1, is on page 2 line 11.
      *>   R5, the footing of K5 has no LINE NUMBER clause: it is not
      *>     presented (GR4c), A is the final body group of page 1 and D is
      *>     after the saved 8: page 2 line 9.
      *>   R6, the footing of K6 is suppressed, which inhibits its
      *>     presentation (§1985:XIII.4.6.4 GR3): D on page 2 line 9 too.
      *> From 2002 the saved integer forces the page advance before any
      *> other body group: pb5823_saved_next_group_fit_test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9540F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB9540F.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2 R3 R4 R5 R6.
       WORKING-STORAGE SECTION.
       01  K1  PIC 9 VALUE 1.
       01  J1  PIC 9 VALUE 1.
       01  K2  PIC 9 VALUE 1.
       01  K3  PIC 9 VALUE 1.
       01  K4  PIC 9 VALUE 1.
       01  K5  PIC 9 VALUE 1.
       01  K6  PIC 9 VALUE 1.
       01  W5  PIC 9 VALUE 1.
       01  PCN PIC 9.
       01  PC REDEFINES PCN PIC X.
       01  LCN PIC 99.
       01  LC REDEFINES LCN PIC XX.
       REPORT SECTION.
       RD  R1 CONTROLS ARE K1 J1
               PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 12 FOOTING 12.
       01  A1 TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC X VALUE "A".
       01  J1F TYPE CF J1 LINE PLUS 0 NEXT GROUP 5.
           02  COLUMN 3 PIC X VALUE "J".
       01  K1F TYPE CF K1 LINE PLUS 1.
           02  COLUMN 5 PIC X VALUE "K".
       RD  R2 CONTROL IS K2
               PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 12 FOOTING 12.
       01  K2H TYPE CH K2 LINE PLUS 0.
           02  COLUMN 3 PIC X VALUE "H".
       01  A2 TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC X VALUE "A".
       01  B2 TYPE DE LINE 5.
           02  COLUMN 1 PIC X VALUE "B".
       RD  R3 CONTROL IS K3
               PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 12 FOOTING 12.
       01  A3 TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC X VALUE "A".
       01  C3 TYPE DE LINE 5 NEXT PAGE.
           02  COLUMN 1 PIC X VALUE "C".
       01  K3F TYPE CF K3 LINE PLUS 0 NEXT GROUP PLUS 1.
           02  COLUMN 3 PIC X VALUE "K".
       RD  R4 CONTROL IS K4
               PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 12 FOOTING 12.
       01  A4 TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC X VALUE "A".
       01  D4 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  K4F TYPE CF K4 LINE PLUS 0 NEXT GROUP 10.
           02  COLUMN 3 PIC X VALUE "K".
       RD  R5 CONTROL IS K5
               PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 12 FOOTING 12.
       01  A5 TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC X VALUE "A".
       01  D5 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  K5F TYPE CF K5.
           02  K5S PIC 9(4) SUM W5.
       RD  R6 CONTROL IS K6
               PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 12 FOOTING 12.
       01  A6 TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC X VALUE "A".
       01  D6 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  K6F TYPE CF K6 LINE PLUS 0.
           02  COLUMN 3 PIC X VALUE "K".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U6 SECTION.
           USE BEFORE REPORTING K6F.
       U6-P.
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PRT.
           INITIATE R1 R2 R3 R4 R5 R6.
           GENERATE A1. GENERATE A1.
           MOVE LINE-COUNTER OF R1 TO LCN.
           MOVE PAGE-COUNTER OF R1 TO PCN.
           DISPLAY "R1 SAVED ON PAGE " PC " LINE-COUNTER " LC.
           TERMINATE R1.
           MOVE LINE-COUNTER OF R1 TO LCN.
           MOVE PAGE-COUNTER OF R1 TO PCN.
           DISPLAY "R1 PAGE " PC " LINE " LC.
           GENERATE A2. GENERATE A2.
           MOVE 2 TO K2.
           GENERATE B2.
           MOVE LINE-COUNTER OF R2 TO LCN.
           MOVE PAGE-COUNTER OF R2 TO PCN.
           DISPLAY "R2 PAGE " PC " LINE " LC.
           TERMINATE R2.
           GENERATE A3. GENERATE A3.
           MOVE 2 TO K3.
           GENERATE C3.
           MOVE LINE-COUNTER OF R3 TO LCN.
           MOVE PAGE-COUNTER OF R3 TO PCN.
           DISPLAY "R3 PAGE " PC " LINE " LC.
           TERMINATE R3.
           GENERATE A4. GENERATE A4.
           MOVE 2 TO K4.
           GENERATE D4.
           MOVE LINE-COUNTER OF R4 TO LCN.
           MOVE PAGE-COUNTER OF R4 TO PCN.
           DISPLAY "R4 PAGE " PC " LINE " LC.
           TERMINATE R4.
           GENERATE A5. GENERATE A5.
           MOVE 2 TO K5.
           GENERATE D5.
           MOVE LINE-COUNTER OF R5 TO LCN.
           MOVE PAGE-COUNTER OF R5 TO PCN.
           DISPLAY "R5 PAGE " PC " LINE " LC.
           TERMINATE R5.
           GENERATE A6. GENERATE A6.
           MOVE 2 TO K6.
           GENERATE D6.
           MOVE LINE-COUNTER OF R6 TO LCN.
           MOVE PAGE-COUNTER OF R6 TO PCN.
           DISPLAY "R6 PAGE " PC " LINE " LC.
           TERMINATE R6.
           CLOSE PRT.
           STOP RUN.
