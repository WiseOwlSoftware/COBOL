      *>--- conformance-case
      *> id: pb7034_report_clause_and_rd_forms_85
      *> rules: [1985-GR-XIII.3.3.1-p1, 1985-FMT-XIII.3.3.2,
      *>    1985-SR-XIII.3.3.3-1, 1985-SR-XIII.3.3.3-2,
      *>    1985-SR-XIII.3.3.3-3, 1985-GR-XIII.3.3.4-1,
      *>    1985-SR-XIII.3.5.3-1, 1985-SR-XIII.3.5.3-2,
      *>    1985-SR-XIII.3.5.3-3, 1985-FMT-XIII.3.5.2,
      *>    1985-GR-XIII.3.5.4-1, 1985-FMT-XIII.3.2.2]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.3.1 p1, clause XIII.3.3.3 SR1 and SR2, clause
      *> XIII.3.3.4 GR1: the REPORTS clause names R2 R1 R3 with the
      *> IS/ARE omitted (the order of names is not significant), each
      *> the subject of one RD, each in one REPORT clause; the file
      *> holds all three reports. §1985:XIII.3.5.3 SR2: the RD
      *> clauses follow the report-name in any order (CONTROL before
      *> PAGE in R1, after it in R3; the PAGE phrases out of the
      *> format's sequence); SR3: LINE-COUNTER is qualified by the
      *> report-name, the highest qualifier. PAGE LIMITS ARE with
      *> LINE, and PAGE alone, and CONTROLS without ARE are all forms
      *> of clause XIII.3.5.2.
      *> DERIVATION. R1: PAGE LIMIT 20, HEADING 1, FIRST DETAIL 3
      *> (LAST DETAIL 15, FOOTING 18). D1 is a body group with a
      *> relative LINE only. INITIATE sets LINE-COUNTER 0 (clause
      *> XIII.3.5.6 GR4). First GENERATE: no body group has yet been
      *> presented on the page and saved next group integer is not set
      *> (clause XIII.3.10.8 GR3b), LINE-COUNTER 0 is less than FIRST
      *> DETAIL 3, so the line is presented on line 3 (GR4b) and LINE-
      *> COUNTER is 3 (GR6d). Second GENERATE: trial sum 3+1 = 4 does
      *> not exceed 15 (GR3b); first line is LINE-COUNTER + 1 = 4
      *> (GR4b); LINE-COUNTER 4. R2 has no PAGE clause: LINE-COUNTER
      *> is 0, first line 0+1 = 1 (GR4d), so 1. The file's lines in
      *> order carry R1 1, R1 2, R2, R3; the read-back shows four
      *> positions of each, the rest being spaces (clause XIII.3.11.4
      *> GR3).
      *> Fails to translate if a clause order, an omitted IS or ARE or
      *> the qualified LINE-COUNTER is refused; or with other lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034B.RPT".
           SELECT CHK ASSIGN TO "PB7034B.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS R2 R1 R3.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-K    PIC 9     VALUE 0.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL
           PAGE LIMITS ARE 20 LINE FIRST DETAIL 3 HEADING 1
           FOOTING 18 LAST DETAIL 15.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "R1".
           02  COLUMN 4 PIC 9 SOURCE WS-K.
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "R2".
       RD  R3 PAGE 30 CONTROLS FINAL.
       01  D3 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "R3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1 TO WS-K.
           GENERATE D1.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "R1 G1 LC " WS-LC-E.
           MOVE 2 TO WS-K.
           GENERATE D1.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "R1 G2 LC " WS-LC-E.
           TERMINATE R1.
           INITIATE R2.
           GENERATE D2.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "R2 G1 LC " WS-LC-E.
           TERMINATE R2.
           INITIATE R3.
           GENERATE D3.
           TERMINATE R3.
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
               DISPLAY "[" WS-LINE(1:4) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
