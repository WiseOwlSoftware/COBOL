      *>--- conformance-case
      *> id: pb7034_line_and_next_group_forms_85
      *> rules: [1985-FMT-XIII.3.15.2, 1985-SR-XIII.3.15.3-3,
      *>     1985-SR-XIII.3.15.3-4, 1985-SR-XIII.3.15.3-8,
      *>     1985-FMT-XIII.3.16.2, 1985-SR-XIII.3.16.3-1,
      *>     1985-SR-XIII.3.16.3-4, 1985-SR-XIII.3.16.3-5,
      *>    1985-FMT-XIII.3.9.2, 1985-SR-XIII.3.9.3-9,
      *>    1985-SR-XIII.3.16.3-3, 1985-GR-XIII.3.16.4-2,
      *>    1985-GR-XIII.3.16.4-4, 1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.15.3 SR3 and SR4 - D1 holds an absolute LINE
      *> before its relative one, D3 two ascending absolute LINE
      *> clauses with NEXT PAGE written without ON in the first; SR8 -
      *> every printable item sits in or under an entry with LINE;
      *> clause XIII.3.16.3 SR1 - every group with NEXT GROUP has a
      *> LINE clause; SR4 - NEXT PAGE only in a body group here, not
      *> in the page footing; SR5 - no NEXT GROUP in the page heading;
      *> clause XIII.3.16.2 - the NEXT GROUP forms integer, PLUS
      *> integer and NEXT PAGE; clause XIII.3.10.8 Table 3.
      *> DERIVATION. PAGE LIMIT 14, HEADING 1, FIRST DETAIL 3, LAST
      *> DETAIL 10, FOOTING 12; the page footing sits on line 13.
      *> GENERATE 1 (D1: LINE 4 then PLUS 2, NEXT GROUP PLUS 1): page
      *> heading P1 on line 1; fit test 3a: LINE-COUNTER 1 is below
      *> the absolute 4, so the group is presented on this page, lines
      *> 4 and 6 (GR4a, clause XIII.3.15.4 GR4); final setting 6b: 6+1
      *> = 7 is below FOOTING 12, so LINE-COUNTER 7. GENERATE 2 (D2:
      *> PLUS 1, NEXT GROUP 9): fit 3b trial sum 7+1 = 8 within 10;
      *> first line 7+1 = 8; final setting 6a: line 8 is below 9, so
      *> LINE-COUNTER 9. GENERATE 3 (D3, NEXT PAGE, lines 5 and 7):
      *> fit 3c: a body group is on the page, so page advance: the
      *> page footing FF on line 13 (page 1),  PAGE-COUNTER 2, LINE-
      *> COUNTER 0, the page heading P2 (LINE-COUNTER 1); saved next
      *> group integer is unset, so D3 is presented, lines 5 and 7
      *> (GR4a), final setting 6d: LINE-COUNTER 7. GENERATE 4 (D4,
      *> NEXT GROUP NEXT PAGE): trial sum 7+1 = 8 within 10, line 8;
      *> final setting 6c: the FOOTING line 12. GENERATE 5 (D2): trial
      *> sum 12+1 = 13 exceeds 10, page advance: FF, PAGE-COUNTER 3,
      *> P3; unset saved integer, LINE-COUNTER 1 is below 3, so line
      *> 3, LINE-COUNTER 9 (6a). TERMINATE presents the page footing:
      *> LINE-COUNTER 13 (clause XIII.3.10.9 GR5c). The file's lines:
      *> P1 a1 b1 c2 FF / P2 d3 e3 f4 FF / P3 c5 FF.
      *> Fails to translate if a LINE or NEXT GROUP form is refused;
      *> or with another counter value, line or page break.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034I.RPT".
           SELECT CHK ASSIGN TO "PB7034I.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-K    PIC 9     VALUE 0.
       01  WS-K-X  PIC X.
       01  WS-PC   PIC 9     VALUE 0.
       01  WS-PC-X PIC X.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 14 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 10 FOOTING 12.
       01  PH1 TYPE PAGE HEADING LINE NUMBER IS 1.
           02  COLUMN 1 PIC X VALUE "P".
           02  COLUMN 2 PIC 9 SOURCE PAGE-COUNTER.
       01  D1 TYPE DETAIL NEXT GROUP IS PLUS 1.
           02  LINE NUMBER IS 4.
               03  COLUMN 1 PIC X VALUE "a".
               03  COLUMN 2 PIC 9 SOURCE WS-K.
           02  LINE NUMBER IS PLUS 2.
               03  COLUMN 1 PIC X VALUE "b".
               03  COLUMN 2 PIC 9 SOURCE WS-K.
       01  D2 TYPE DETAIL LINE NUMBER IS PLUS 1 NEXT GROUP 9.
           02  COLUMN 1 PIC X VALUE "c".
           02  COLUMN 2 PIC 9 SOURCE WS-K.
       01  D3 TYPE DETAIL.
           02  LINE NUMBER IS 5 NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "d".
               03  COLUMN 2 PIC 9 SOURCE WS-K.
           02  LINE NUMBER IS 7.
               03  COLUMN 1 PIC X VALUE "e".
               03  COLUMN 2 PIC 9 SOURCE WS-K.
       01  D4 TYPE DETAIL LINE NUMBER IS PLUS 1
               NEXT GROUP IS NEXT PAGE.
           02  COLUMN 1 PIC X VALUE "f".
           02  COLUMN 2 PIC 9 SOURCE WS-K.
       01  PF1 TYPE PAGE FOOTING LINE NUMBER IS 13.
           02  COLUMN 1 PIC XX VALUE "FF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1 TO WS-K.
           GENERATE D1.
           PERFORM SHOW-COUNTERS.
           MOVE 2 TO WS-K.
           GENERATE D2.
           PERFORM SHOW-COUNTERS.
           MOVE 3 TO WS-K.
           GENERATE D3.
           PERFORM SHOW-COUNTERS.
           MOVE 4 TO WS-K.
           GENERATE D4.
           PERFORM SHOW-COUNTERS.
           MOVE 5 TO WS-K.
           GENERATE D2.
           PERFORM SHOW-COUNTERS.
           TERMINATE R1.
           MOVE 0 TO WS-K.
           PERFORM SHOW-COUNTERS.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       SHOW-COUNTERS.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-X.
           MOVE WS-K TO WS-K-X.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "G" WS-K-X " PC " WS-PC-X " LC " WS-LC-E.

       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   IF WS-I NOT > 40
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:2) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
