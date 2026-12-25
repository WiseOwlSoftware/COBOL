      *>--- conformance-case
      *> id: pb7034_io_control_and_select_forms_85
      *> rules: [1985-SR-XIII.1.2.4-p1, 1985-SR-XIII.2.4.3-1,
      *>    1985-FMT-VII.2.7.2, 1985-FMT-VII.2.10.2]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11, multiple-file-tape-removed-2002, padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> clause XIII.1.2.4 p1 - the SOURCE clauses of the Report
      *> Section use a Working-Storage item (WS-SUB), never a sum
      *> counter, LINE-COUNTER or PAGE-COUNTER, as the subscript;
      *> clause XIII.2.4.3 SR1 - the clauses of I-O-CONTROL are in an
      *> order other than the format's: SAME, MULTIPLE FILE TAPE,
      *> SAME, MULTIPLE FILE TAPE, each repeated, with SAME AREA FOR
      *> written with and without AREA and FOR (clause XIII.2.4.3 SR2:
      *> report files in a MULTIPLE FILE TAPE and in SAME clauses
      *> without RECORD); the SELECT entries carry RESERVE with and
      *> without AREAS, PADDING with and without CHARACTER and IS,
      *> ORGANIZATION and ACCESS in either order (clause XIII.2.3.2).
      *> DERIVATION. WS-T holds A, B, C. Each of the seven reports is
      *> initiated and generated three times, with WS-SUB 1, 2, 3
      *> subscripting WS-T in the SOURCE of its detail line; one
      *> report file is open at a time, as the files of a SAME clause
      *> require. Each OPEN OUTPUT, CLOSE and the terminate succeed,
      *> so every I-O status reads 00 (clause XIII.4.2.4 GR4). PRT1
      *> holds the lines A, B, C in order; the read-back of that file
      *> shows them.
      *> Fails to translate if an I-O-CONTROL order, a SELECT form or
      *> the subscripted SOURCE is refused; or with other statuses or
      *> lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "PB7034K1.RPT"
               FILE STATUS IS ST1
               RESERVE 2 AREAS.
           SELECT PRT2 ASSIGN TO "PB7034K2.RPT"
               FILE STATUS IS ST2
               RESERVE 2.
           SELECT PRT3 ASSIGN TO "PB7034K3.RPT"
               FILE STATUS IS ST3
               PADDING CHARACTER IS PAD-C.
           SELECT PRT4 ASSIGN TO "PB7034K4.RPT"
               FILE STATUS IS ST4
               PADDING CHARACTER " ".
           SELECT PRT5 ASSIGN TO "PB7034K5.RPT"
               FILE STATUS IS ST5
               PADDING PAD-C.
           SELECT PRT6 ASSIGN TO "PB7034K6.RPT"
               FILE STATUS IS ST6
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT PRT7 ASSIGN TO "PB7034K7.RPT"
               FILE STATUS IS ST7
               ACCESS SEQUENTIAL
               ORGANIZATION SEQUENTIAL.
           SELECT CHK ASSIGN TO "PB7034K1.RPT".
       I-O-CONTROL.
           SAME PRT4 PRT5
           MULTIPLE FILE TAPE CONTAINS PRT1 POSITION 1 PRT2 POSITION 2
           SAME AREA FOR PRT6 PRT7
           MULTIPLE FILE TAPE CONTAINS PRT3.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       FD  PRT3 REPORT IS R3.
       FD  PRT4 REPORT IS R4.
       FD  PRT5 REPORT IS R5.
       FD  PRT6 REPORT IS R6.
       FD  PRT7 REPORT IS R7.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-SUB  PIC 9     VALUE 1.
       01  WS-TAB.
           05  WS-T PIC X OCCURS 3 TIMES.
       01  PAD-C   PIC X     VALUE "*".
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       01  ST5 PIC XX.
       01  ST6 PIC XX.
       01  ST7 PIC XX.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-T (WS-SUB).
       RD  R2.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-T (WS-SUB).
       RD  R3.
       01  D3 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-T (WS-SUB).
       RD  R4.
       01  D4 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-T (WS-SUB).
       RD  R5.
       01  D5 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-T (WS-SUB).
       RD  R6.
       01  D6 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-T (WS-SUB).
       RD  R7.
       01  D7 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE WS-T (WS-SUB).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO WS-T (1).
           MOVE "B" TO WS-T (2).
           MOVE "C" TO WS-T (3).
           OPEN OUTPUT PRT1.
           MOVE 1 TO WS-SUB.
           INITIATE R1.
           PERFORM 3 TIMES
               GENERATE D1
               ADD 1 TO WS-SUB
           END-PERFORM.
           TERMINATE R1.
           CLOSE PRT1.
           DISPLAY "F1 " ST1.
           OPEN OUTPUT PRT2.
           MOVE 1 TO WS-SUB.
           INITIATE R2.
           PERFORM 3 TIMES
               GENERATE D2
               ADD 1 TO WS-SUB
           END-PERFORM.
           TERMINATE R2.
           CLOSE PRT2.
           DISPLAY "F2 " ST2.
           OPEN OUTPUT PRT3.
           MOVE 1 TO WS-SUB.
           INITIATE R3.
           PERFORM 3 TIMES
               GENERATE D3
               ADD 1 TO WS-SUB
           END-PERFORM.
           TERMINATE R3.
           CLOSE PRT3.
           DISPLAY "F3 " ST3.
           OPEN OUTPUT PRT4.
           MOVE 1 TO WS-SUB.
           INITIATE R4.
           PERFORM 3 TIMES
               GENERATE D4
               ADD 1 TO WS-SUB
           END-PERFORM.
           TERMINATE R4.
           CLOSE PRT4.
           DISPLAY "F4 " ST4.
           OPEN OUTPUT PRT5.
           MOVE 1 TO WS-SUB.
           INITIATE R5.
           PERFORM 3 TIMES
               GENERATE D5
               ADD 1 TO WS-SUB
           END-PERFORM.
           TERMINATE R5.
           CLOSE PRT5.
           DISPLAY "F5 " ST5.
           OPEN OUTPUT PRT6.
           MOVE 1 TO WS-SUB.
           INITIATE R6.
           PERFORM 3 TIMES
               GENERATE D6
               ADD 1 TO WS-SUB
           END-PERFORM.
           TERMINATE R6.
           CLOSE PRT6.
           DISPLAY "F6 " ST6.
           OPEN OUTPUT PRT7.
           MOVE 1 TO WS-SUB.
           INITIATE R7.
           PERFORM 3 TIMES
               GENERATE D7
               ADD 1 TO WS-SUB
           END-PERFORM.
           TERMINATE R7.
           CLOSE PRT7.
           DISPLAY "F7 " ST7.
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
               DISPLAY "[" WS-LINE(1:1) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
