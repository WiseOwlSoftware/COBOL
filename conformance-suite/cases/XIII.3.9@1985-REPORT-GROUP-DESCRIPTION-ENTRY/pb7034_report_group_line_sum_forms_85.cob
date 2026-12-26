      *>--- conformance-case
      *> id: pb7034_report_group_line_sum_forms_85
      *> rules: [1985-FMT-XIII.3.9.2, 1985-FMT-XIII.3.5.2,
      *>    1985-FMT-XIII.3.8.2, 1985-FMT-XIII.3.19.2,
      *>    1985-SR-XIII.3.9.3-5, 1985-FMT-XIII.3.17.2, 1985-GR-XIII.3.19.4-2,
      *>    1985-GR-XIII.3.19.4-8, 1985-GR-XIII.3.10.4-p2]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.9.2 format 3 - LINE NUMBER IS integer, with and
      *> without ON NEXT PAGE, with NUMBER and IS omitted, and PLUS;
      *> COLUMN NUMBER IS; VALUE IS; SIGN with LEADING SEPARATE and
      *> neither SIGN IS nor CHARACTER; BLANK WHEN ZERO; SUM with
      *> several identifiers and UPON with several detail groups, and
      *> a second SUM clause. clause XIII.3.5.2 and clause XIII.3.8.2
      *> - PAGE LIMIT IS integer LINE.
      *> DERIVATION. R1 has a page of 20 lines and first detail line
      *> 2. INITIATE sets PAGE-COUNTER to 1. DA: absolute line 3 on
      *> page 1. DB: absolute line 5 ON NEXT PAGE: a new page, page 2,
      *> line 5. DC: line 7 NEXT PAGE: page 3, line 7. DD: PLUS 1,
      *> line 8; DX: PLUS 1, line 9, both on page 3. PAGE-COUNTER is 3
      *> (fit test, clause XIII.3.10.8 GR3c: a body group has been
      *> presented on the page, so the report writer control system
      *> executes page advance processing). The read-back shows A1,
      *> B2, C3, D4, E5 in that order, each two characters in the
      *> eight shown positions. R2: DG presents the sign "-" before 05
      *> in columns 1 to 3 (SIGN LEADING SEPARATE, clause XIII.3.17.4
      *> GR3) and a blank in columns 5 and 6, the value being zero
      *> (BLANK WHEN ZERO). DU1 shows WS-A, DU2 shows WS-B, DH the
      *> group HG with its two items H and I in columns 1 and 3. At
      *> TERMINATE the control footing for FINAL shows the sum
      *> counter. The first SUM clause names addends WS-A and WS-B for
      *> DU1 and DU2; the second, WS-C, for DU1: GENERATE DU1 adds 1 +
      *> 2 + 4 = 7 and GENERATE DU2 adds 1 + 2 = 3, the counter is 010
      *> (clause XIII.3.19.4 GR9c, subtotalling with UPON).
      *> Fails to translate if a form of the format is refused; or
      *> with other lines or another page count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034N.RPT".
           SELECT CHK ASSIGN TO "PB7034N.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A    PIC 9     VALUE 1.
       01  WS-B    PIC 9     VALUE 2.
       01  WS-C    PIC 9     VALUE 4.
       01  WS-N    PIC S99   VALUE -5.
       01  WS-Z    PIC 99    VALUE 0.
       01  WS-PC   PIC 99    VALUE 0.
       01  WS-PX   PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINE FIRST DETAIL 2.
       01  DA TYPE DETAIL.
           02  PIC XX LINE NUMBER IS 3 COLUMN NUMBER IS 1
               VALUE IS "A1".
       01  DB TYPE DETAIL.
           02  PIC XX LINE NUMBER IS 5 ON NEXT PAGE COLUMN 1
               VALUE "B2".
       01  DC TYPE DETAIL.
           02  PIC XX LINE 7 NEXT PAGE COLUMN 1 VALUE "C3".
       01  DD TYPE DETAIL.
           02  PIC XX LINE NUMBER PLUS 1 COLUMN 1 VALUE "D4".
       01  DX TYPE DETAIL.
           02  PIC XX LINE IS PLUS 1 COLUMN 1 VALUE "E5".
       RD  R2 CONTROLS FINAL.
       01  DG LINE PLUS 1 TYPE DETAIL.
           02  PIC S99 LEADING SEPARATE COLUMN 1 SOURCE WS-N.
           02  PIC 99 BLANK WHEN ZERO COLUMN 5 SOURCE WS-Z.
       01  DU1 LINE PLUS 1 TYPE DETAIL.
           02  PIC 9 COLUMN 1 SOURCE WS-A.
       01  DU2 LINE PLUS 1 TYPE DETAIL.
           02  PIC 9 COLUMN 1 SOURCE WS-B.
       01  DH LINE PLUS 1 TYPE DETAIL.
           02  HG.
               03  PIC X COLUMN 1 VALUE "H".
               03  PIC X COLUMN 3 VALUE "I".
       01  CFF LINE PLUS 1 TYPE CONTROL FOOTING FINAL.
           02  PIC 999 COLUMN 1 SUM WS-A WS-B UPON DU1 DU2
               SUM WS-C UPON DU1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           GENERATE DB.
           GENERATE DC.
           GENERATE DD.
           GENERATE DX.
           MOVE PAGE-COUNTER OF R1 TO WS-PC.
           MOVE WS-PC TO WS-PX.
           TERMINATE R1.
           INITIATE R2.
           GENERATE DG.
           GENERATE DU1.
           GENERATE DU2.
           GENERATE DH.
           TERMINATE R2.
           CLOSE PRT.
           DISPLAY "PAGES " WS-PX.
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
               DISPLAY "[" WS-LINE(1:8) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
