      *>--- conformance-case
      *> id: pb7034_page_advance_and_fit_test_85
      *> rules: [1985-GR-XIII.3.10.2-p6, 1985-GR-XIII.3.10.2-p9,
      *>    1985-SR-XIII.3.15.3-9, 1985-SR-XIII.3.15.3-2,
      *>    1985-SR-XIII.3.8.3-9]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.10.2 p6 (fit test rules) and p8, p9 (first
      *> print line position rules, and the rules for a second and
      *> later print line), clause XIII.3.15.3 SR9 (the first LINE
      *> clause of a page footing is absolute) and SR2 (the group
      *> entry holds LINE clauses on its subordinate entries only),
      *> clause XIII.3.15.4 GR4, clause XIII.3.5.5 GR4 and GR5, clause
      *> XIII.3.5.6 GR4 (PAGE-COUNTER, LINE-COUNTER after a page
      *> advance).
      *> DERIVATION. PAGE LIMIT 12, HEADING 1, FIRST DETAIL 3, LAST
      *> DETAIL 8, FOOTING 10, so the page footing region is lines 11
      *> and 12 (clause XIII.3.8.5 Table 1). D1 is a two-line body
      *> group, both LINE clauses relative. INITIATE: LINE-COUNTER 0,
      *> PAGE-COUNTER 1. GENERATE 1: no body group has been presented,
      *> saved next group integer is unset (clause XIII.3.10.8 GR3b),
      *> LINE-COUNTER 0 is below FIRST DETAIL 3, so line 1 of the
      *> group is line 3 (GR4b) and the second line is 3+1 = 4 (clause
      *> XIII.3.15.4 GR4); LINE-COUNTER 4. GENERATE 2: trial sum 4+1+1
      *> = 6 does not exceed LAST DETAIL 8, so first line 4+1 = 5
      *> (GR4b), second 6, LINE-COUNTER 6. GENERATE 3: 6+2 = 8, lines
      *> 7 and 8, LINE-COUNTER 8, PAGE-COUNTER 1. GENERATE 4: trial
      *> sum 8+2 = 10 exceeds 8, so the RWCS advances the page: the
      *> page footing is presented on its absolute line 11, PAGE-
      *> COUNTER becomes 2 (clause XIII.3.5.5 GR5) and LINE-COUNTER 0
      *> (clause XIII.3.5.6 GR4), the page heading is presented on its
      *> line 1 (LINE-COUNTER 1, clause XIII.3.10.7 GR4a); no body
      *> group is on the page and the saved next group integer is
      *> unset, so the group is presented: LINE-COUNTER 1 is below 3,
      *> lines 3 and 4, LINE-COUNTER 4. GENERATE 5: 4+2 = 6, lines 5
      *> and 6, LINE-COUNTER 6. TERMINATE presents the last page's
      *> footing on line 11, LINE-COUNTER 11 (clause XIII.3.10.9
      *> GR5c). The file's lines are PAGE1, 1A 1B 2A 2B 3A 3B, END,
      *> PAGE2, 4A 4B 5A 5B, END.
      *> Fails to translate if the entries are refused; or with other
      *> numbers, a page footing not at its line, or a body group
      *> split across pages.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034D.RPT".
           SELECT CHK ASSIGN TO "PB7034D.RPT".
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
       01  WS-PC   PIC 9     VALUE 0.
       01  WS-PC-X PIC X.
       01  WS-K-X  PIC X.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 10.
       01  PH1 TYPE PAGE HEADING LINE NUMBER IS 1.
           02  COLUMN 1 PIC X(4) VALUE "PAGE".
           02  COLUMN 5 PIC 9 SOURCE PAGE-COUNTER.
       01  D1 TYPE DETAIL.
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE WS-K.
               03  COLUMN 2 PIC X VALUE "A".
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE WS-K.
               03  COLUMN 2 PIC X VALUE "B".
       01  PF1 TYPE PAGE FOOTING LINE NUMBER IS 11.
           02  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 5
               GENERATE D1
               MOVE PAGE-COUNTER TO WS-PC
               MOVE LINE-COUNTER TO WS-LC
               MOVE WS-LC TO WS-LC-E
               MOVE WS-PC TO WS-PC-X
               MOVE WS-K TO WS-K-X
               DISPLAY "G" WS-K-X " PC " WS-PC-X " LC " WS-LC-E
           END-PERFORM.
           TERMINATE R1.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           MOVE WS-PC TO WS-PC-X.
           DISPLAY "T  PC " WS-PC-X " LC " WS-LC-E.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.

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
               DISPLAY "[" WS-LINE(1:5) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
