      *>--- conformance-case
      *> id: pb7034_report_group_clause_forms_85
      *> rules: [1985-FMT-XIII.3.9.2, 1985-FMT-XIII.3.5.2,
      *>    1985-FMT-XIII.3.8.2, 1985-FMT-XIII.3.19.2,
      *>    1985-SR-XIII.3.19.3-4, 1985-SR-XIII.3.9.3-11]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.9.2 - report group entries of formats 1, 2 and
      *> 3 with the clauses in the order the formats print, in the
      *> forms the format allows: LINE NUMBER IS with ON NEXT PAGE,
      *> without ON, without NEXT PAGE and with PLUS; NEXT GROUP with
      *> and without IS, an integer, PLUS and NEXT PAGE; TYPE IS with
      *> REPORT, PAGE, CONTROL HEADING and its CH abbreviation,
      *> DETAIL, DE, CONTROL FOOTING and PAGE FOOTING; USAGE IS
      *> DISPLAY, USAGE DISPLAY and DISPLAY; PICTURE IS and PIC; SIGN
      *> LEADING and TRAILING SEPARATE with and without CHARACTER;
      *> JUSTIFIED and JUST with and without RIGHT; BLANK WHEN ZERO
      *> and BLANK ZERO; COLUMN with and without NUMBER and IS; VALUE
      *> IS; SUM with several identifiers, UPON with several detail
      *> groups and a repeated SUM, RESET with and without ON, naming
      *> FINAL or a control; GROUP with and without INDICATE. clause
      *> XIII.3.5.2 and clause XIII.3.8.2 - the RD of RP writes
      *> CONTROLS without the word ARE and PAGE LIMIT IS with LINES,
      *> and R1 writes PAGE 12 LINES without LIMIT.
      *> DERIVATION. RP is described and never initiated, so it prints
      *> nothing and no rule of its description changes the output:
      *> the output is that of R1, which presents D1 once. D1 is a
      *> body group with a relative LINE and no NEXT GROUP, PAGE 12,
      *> FIRST DETAIL 3: the first line is 3 (clause XIII.3.10.8 GR4b)
      *> and holds "ok" (VALUE of the item). The read-back shows two
      *> positions. The entries of RP are the legal forms of the
      *> formats: each LINE clause is inside the region of its group
      *> type (detail 5 to 50, control footing 5 to 55, page footing
      *> 56 to 60), no entry with LINE has a subordinate LINE, GROUP
      *> INDICATE is in a detail group only, SUM only in the control
      *> footing, VALUE with COLUMN.
      *> Fails to translate if a form is refused; or with another
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034M.RPT".
           SELECT CHK ASSIGN TO "PB7034M.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 RP.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A    PIC 99    VALUE 1.
       01  WS-B    PIC 99    VALUE 2.
       01  WS-C    PIC X     VALUE "C".
       01  WS-N    PIC S9(3) VALUE 5.
       01  WS-T    PIC X(4)  VALUE "TEXT".
       REPORT SECTION.
       RD  R1 PAGE 12 LINES FIRST DETAIL 3.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "ok".
       RD  RP CONTROLS FINAL WS-C
           PAGE LIMIT IS 60 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 50 FOOTING 55.
       01  DA LINE NUMBER IS 6 ON NEXT PAGE NEXT GROUP IS 12
               TYPE IS DETAIL USAGE IS DISPLAY.
           02  PICTURE IS S9(3) USAGE IS DISPLAY
               SIGN IS LEADING SEPARATE CHARACTER
               COLUMN NUMBER IS 3 SOURCE IS WS-N.
       01  DB LINE 7 NEXT PAGE NEXT GROUP PLUS 2
               TYPE DETAIL DISPLAY.
           02  PIC IS X(4) USAGE DISPLAY JUSTIFIED RIGHT
               COLUMN NUMBER 3 SOURCE WS-T.
       01  DC LINE PLUS 1 NEXT GROUP IS NEXT PAGE
               TYPE DE USAGE DISPLAY.
           02  PIC X(4) DISPLAY JUST COLUMN IS 3 VALUE IS "ABCD"
               GROUP INDICATE.
       01  DD LINE NUMBER PLUS 1 TYPE IS DETAIL.
           02  PIC S99 SIGN TRAILING SEPARATE BLANK ZERO
               COLUMN 3 SOURCE WS-N GROUP.
       01  DG LINE IS 8 TYPE DETAIL.
           02  PIC X(4) JUSTIFIED COLUMN 3 VALUE "WXYZ"
               GROUP INDICATE.
       01  DF TYPE DETAIL.
           02  LINE 9 DISPLAY.
               03  PIC X COLUMN 1 VALUE "F".
           02  LINE NUMBER IS PLUS 1 USAGE IS DISPLAY.
               03  PIC X COLUMN 1 VALUE "G".
       01  H1 LINE PLUS 1 TYPE CONTROL HEADING WS-C.
           02  PIC X COLUMN 1 VALUE "H".
       01  H2 LINE PLUS 1 TYPE CH FINAL.
           02  PIC X COLUMN 1 VALUE "I".
       01  F1 TYPE IS CONTROL FOOTING WS-C.
           02  PIC 999 LINE 20 COLUMN 1 SUM WS-A WS-B UPON DA DB
               SUM WS-A UPON DA RESET ON FINAL.
           02  PIC 999 LINE PLUS 1 COLUMN 1 SUM WS-A RESET WS-C.
           02  PIC 999 LINE PLUS 1 COLUMN 1 SUM WS-A RESET FINAL.
           02  PIC 999 LINE PLUS 1 COLUMN 1 SUM WS-A RESET ON WS-C.
       01  PF1 LINE 56 TYPE PAGE FOOTING.
           02  PIC X COLUMN 1 VALUE "P".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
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
               DISPLAY "[" WS-LINE(1:2) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
