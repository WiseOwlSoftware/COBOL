      *>--- conformance-case
      *> id: pb9112_saved_next_group_line_counter_85
      *> rules: [1985-GR-XIII.3.10.8-3, 1985-SR-XIII.3.8.3-9]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB9112 - LINE-COUNTER while a body group is placed after a
      *> saved absolute NEXT GROUP integer.
      *> §1985:XIII.3.10.8 GR3b (a group of relative lines): "If saved next
      *> group integer was so set, the report writer control system (RWCS)
      *> moves the saved next group integer into LINE-COUNTER, resets saved
      *> next group integer to zero, and computes a trial sum in a work
      *> location." When the trial sum passes the lower limit a second page
      *> advance follows, and its page footing reads that LINE-COUNTER. GR3a
      *> moves the integer for a group that begins with an absolute line.
      *> The later editions do not: pb9112_saved_next_group_line_counter.
      *> DERIVATION. FIRST DETAIL 2, LAST DETAIL 6, FOOTING 8. A is LINE
      *> PLUS 1 NEXT GROUP 5. A prints on 2 (LINE-COUNTER 5), then on 6: 5 is
      *> not above 6, so it is saved and LINE-COUNTER is FOOTING, 8.
      *>   R1, no page heading, then B, two relative lines: 8 + 2 passes 6,
      *>     page footing of page 1 at 8. After the saved 5, lines 6 and 7:
      *>     7 passes 6, page footing of page 2 at 5. Page 3: B on
      *>     2 and 3; TERMINATE prints the last page footing at 3.
      *>   R2, a page heading on line 1: the same, page 2 at 5.
      *>   R3, then C, LINE 4: 4 is not above 8, page footing at 8; 4 is not
      *>     above the saved 5, page footing of page 2 at 5; page 3: C on 4.
      *>   R4, then E, one relative line, which fits after 5: E on 6 of page
      *>     2; the page footings are at 8 and 6.
      *>   R5, then C5, LINE 6: page footing at 8; 6 is above the saved
      *>     5 (GR3a), so C5 is on 6 of page 2, after one page advance;
      *>     the page footings are at 8 and 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9112L5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB9112L5.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2 R3 R4 R5.
       WORKING-STORAGE SECTION.
       01  PCN PIC 9.
       01  PC REDEFINES PCN PIC X.
       01  LCN PIC 99.
       01  LC REDEFINES LCN PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2
               LAST DETAIL 6 FOOTING 8.
       01  A1 TYPE DE LINE PLUS 1 NEXT GROUP 5.
           02  COLUMN 1 PIC X VALUE "A".
       01  B1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
       01  F1 TYPE PF LINE 10.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R2 PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2
               LAST DETAIL 6 FOOTING 8.
       01  H2 TYPE PH LINE 1.
           02  COLUMN 1 PIC X VALUE "H".
       01  A2 TYPE DE LINE PLUS 1 NEXT GROUP 5.
           02  COLUMN 1 PIC X VALUE "A".
       01  B2 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
       01  F2 TYPE PF LINE 10.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R3 PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2
               LAST DETAIL 6 FOOTING 8.
       01  A3 TYPE DE LINE PLUS 1 NEXT GROUP 5.
           02  COLUMN 1 PIC X VALUE "A".
       01  C3 TYPE DE LINE 4.
           02  COLUMN 1 PIC X VALUE "C".
       01  F3 TYPE PF LINE 10.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R4 PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2
               LAST DETAIL 6 FOOTING 8.
       01  A4 TYPE DE LINE PLUS 1 NEXT GROUP 5.
           02  COLUMN 1 PIC X VALUE "A".
       01  E4 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "E".
       01  F4 TYPE PF LINE 10.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R5 PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2
               LAST DETAIL 6 FOOTING 8.
       01  A5 TYPE DE LINE PLUS 1 NEXT GROUP 5.
           02  COLUMN 1 PIC X VALUE "A".
       01  C5 TYPE DE LINE 6.
           02  COLUMN 1 PIC X VALUE "C".
       01  F5 TYPE PF LINE 10.
           02  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING F1.
       U1-P.
           MOVE PAGE-COUNTER OF R1 TO PCN.
           MOVE LINE-COUNTER OF R1 TO LCN.
           DISPLAY "R1 PAGE " PC " FOOTING AT " LC.
       U2 SECTION.
           USE BEFORE REPORTING F2.
       U2-P.
           MOVE PAGE-COUNTER OF R2 TO PCN.
           MOVE LINE-COUNTER OF R2 TO LCN.
           DISPLAY "R2 PAGE " PC " FOOTING AT " LC.
       U3 SECTION.
           USE BEFORE REPORTING F3.
       U3-P.
           MOVE PAGE-COUNTER OF R3 TO PCN.
           MOVE LINE-COUNTER OF R3 TO LCN.
           DISPLAY "R3 PAGE " PC " FOOTING AT " LC.
       U4 SECTION.
           USE BEFORE REPORTING F4.
       U4-P.
           MOVE PAGE-COUNTER OF R4 TO PCN.
           MOVE LINE-COUNTER OF R4 TO LCN.
           DISPLAY "R4 PAGE " PC " FOOTING AT " LC.
       U5 SECTION.
           USE BEFORE REPORTING F5.
       U5-P.
           MOVE PAGE-COUNTER OF R5 TO PCN.
           MOVE LINE-COUNTER OF R5 TO LCN.
           DISPLAY "R5 PAGE " PC " FOOTING AT " LC.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PRT.
           INITIATE R1 R2 R3 R4 R5.
           GENERATE A1. GENERATE A1. GENERATE B1. TERMINATE R1.
           GENERATE A2. GENERATE A2. GENERATE B2. TERMINATE R2.
           GENERATE A3. GENERATE A3. GENERATE C3. TERMINATE R3.
           GENERATE A4. GENERATE A4. GENERATE E4. TERMINATE R4.
           GENERATE A5. GENERATE A5. GENERATE C5. TERMINATE R5.
           CLOSE PRT.
           STOP RUN.
