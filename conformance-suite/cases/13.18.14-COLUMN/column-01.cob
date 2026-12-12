      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c03_report_column_absent_not_printed
      *> rules: [GR-13.18.14.4-1, GR-13.18.14.4-11]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.14.4 GR1 and GR11 - an entry with no COLUMN clause
      *> is not printed; a LINE with no printable item is a blank line
      *>
      *> "1) The COLUMN clause defines one or more printable items. If a
      *> COLUMN clause is not specified, the items are not printed."
      *>   cite.py: OK  §2023:13.18.14.4 GR1  (General rules)
      *> "11) If an entry containing a LINE clause has no subordinate
      *> entry defining a printable item, the resultant report line
      *> will be blank."
      *>   cite.py: OK  §2023:13.18.14.4 GR11  (General rules)
      *> Placement (RD with no PAGE clause = one page of indefinite
      *> length, every LINE clause relative):
      *>   "If integer-1 is not specified, the report consists of a
      *>   single page of indefinite length"
      *>   cite.py: OK  §2023:13.18.39.4 GR2a  (General rules)
      *>   "If the report is not divided into pages, all its LINE
      *>   clauses shall be relative."
      *>   cite.py: OK  §2023:13.18.35.3 SR5  (Syntax rules)
      *>   "If the first LINE NUMBER clause of the report group is
      *>   relative and the report is not divided into pages, the report
      *>   group's first line number is obtained by adding integer-2 to
      *>   the current value of the report's LINE-COUNTER"
      *>   cite.py: OK  §2023:13.18.35.4 GR5 5. c)  (General rules)
      *>   subsequent relative LINE: "the new line number is determined
      *>   by adding integer-2 to the report's LINE-COUNTER"
      *>   cite.py: OK  §2023:13.18.35.4 GR7b  (General rules)
      *>   "Any unoccupied columns in each print line are filled with
      *>   space characters."
      *>   cite.py: OK  §2023:13.18.14.4 GR10  (General rules)
      *>
      *> DERIVATION. LINE-COUNTER starts at 0 (INITIATE); DET is one
      *> report group of four relative lines, so lines 1, 2, 3, 4.
      *>   line 1: COLUMN 1 "ONE", an entry SOURCE WS-HID with NO COLUMN
      *>           clause (GR1: not printed), COLUMN 5 "TWO"
      *>           -> "ONE TWO" (column 4 unoccupied -> space, GR10).
      *>           If GR1 were broken, "HIDE" would appear in the line.
      *>   line 2: a LINE entry with NO subordinate entry -> blank
      *>   (GR11).
      *>   line 3: a LINE entry whose only subordinate has no COLUMN
      *>           clause, so it defines no printable item -> blank
      *>           (GR11 with GR1).
      *>   line 4: COLUMN 1 "THREE".
      *> The read-back numbers every physical line, blanks included
      *> (a second SELECT over the file with a one-character record,
      *> the reader the 85 golden pb484_report_line_placement uses).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C03H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "l1c03h.txt".
           SELECT CHK ASSIGN TO "l1c03h.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-H.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-HID  PIC X(4)  VALUE "HIDE".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-H.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "ONE".
               03  PIC X(4) SOURCE WS-HID.
               03  COLUMN 5 PIC X(3) VALUE "TWO".
           02  LINE PLUS 1.
           02  LINE PLUS 1.
               03  PIC X(4) SOURCE WS-HID.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "THREE".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-H.
           GENERATE DET.
           TERMINATE R-H.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:8) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM L1C03H.
      *>--- test
      *> id: l1c03_report_column_synonyms_printable_size
      *> rules: [SR-13.18.14.3-1, GR-13.18.14.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.14.3 SR1 and §2023:13.18.14.4 GR3 - COLUMN / COL /
      *> COLUMNS / COLS are one clause; printable-size comes from the
      *> PICTURE, or with no PICTURE from the VALUE literal
      *>
      *> "1. COLUMN, COL, COLUMNS, and COLS are synonyms."
      *>   cite.py: OK  §2023:13.18.14.3   (Syntax rules)   (rule 1.)
      *> "3) The printable-size of a printable item is the number of
      *> columns required for printing the characters described by the
      *> item's PICTURE clause or, in the absence of a PICTURE clause,
      *> the literal specified in the VALUE clause. There is a
      *> one-to-one correspondence between a column and a character in
      *> an alphanumeric character set."
      *>   cite.py: OK  §2023:13.18.14.4 GR3  (General rules)
      *> Relative placement: "The position of the item's leftmost
      *> character is obtained by adding integer-2 to the current
      *> line's horizontal counter."
      *>   cite.py: OK  §2023:13.18.14.4 GR8  (General rules)
      *> "The rightmost column position of each printable item becomes
      *> the new value of the horizontal counter."
      *>   cite.py: OK  §2023:13.18.14.4 GR9  (General rules)
      *> Absolute with no LEFT/CENTER/RIGHT: "LEFT is assumed."
      *>   cite.py: OK  §2023:13.18.14.3 SR9  (Syntax rules)
      *> "Any unoccupied columns in each print line are filled with
      *> space characters."  cite.py: OK  §2023:13.18.14.4 GR10
      *> Lines: unpaged report, relative LINE clauses, first group at
      *> LINE-COUNTER 0 + 1 (cite.py: OK §2023:13.18.35.4 GR5 5. c)), each
      *> next group at LINE-COUNTER + 1.
      *> Edition: the COL / COLS / COLUMNS spellings and COLUMN PLUS
      *> are 2002 introductions (COBOL-85 has only COLUMN NUMBER
      *> IS integer-1), so this golden runs at 2002.
      *>
      *> DERIVATION of each expected report line.
      *>   L1 (SR1): COLUMN 1 "A", COL 3 "B", COLS 5 "C", COLUMNS 7 "D",
      *>       COL NUMBER IS 9 "E", COLUMN NUMBERS 11 "F" - every
      *>       spelling places its item at its own integer-1 (LEFT):
      *>       "A B C D E F".
      *>   L2 (GR3 via the horizontal counter, each item followed by
      *>       COLUMN PLUS 1 "|", so each "|" lands one column after the
      *>       previous item's rightmost column):
      *>       PIC 9(3)V99 = 12.34 -> 5 columns "01234" (V prints none)
      *>       PIC S999 SIGN LEADING SEPARATE = -12 -> 4 columns "-012"
      *>       PIC -ZZ9.99 = -12.34 -> 7 columns "- 12.34"
      *>       VALUE "ABC", no PICTURE -> 3 columns "ABC"
      *>       -> "01234|-012|- 12.34|ABC|".
      *>   L3 (GR3, PICTURE wins over the VALUE literal): COLUMN 1
      *>       PIC X(4) VALUE "PQ" -> printable-size 4 from the PICTURE
      *>       (not 2 from the literal), so the relative "|" lands at
      *>       column 5: "PQ  |".
      *> (A COLUMN RIGHT / CENTER leg is deliberately absent: the
      *> alignment phrase has no grammar surface yet - open defect
      *> kb/Work PB1220, a different rule.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C03J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "l1c03j.txt".
           SELECT CHK ASSIGN TO "l1c03j.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-J.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9(3)V99 VALUE 12.34.
       01  WS-S    PIC S999    VALUE -12.
       01  WS-E    PIC S99V99  VALUE -12.34.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-J.
       01  DET1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
           03  COL 3 PIC X VALUE "B".
           03  COLS 5 PIC X VALUE "C".
           03  COLUMNS 7 PIC X VALUE "D".
           03  COL NUMBER IS 9 PIC X VALUE "E".
           03  COLUMN NUMBERS 11 PIC X VALUE "F".
       01  DET2 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(3)V99 SOURCE WS-N.
           03  COLUMN PLUS 1 PIC X VALUE "|".
           03  COLUMN PLUS 1 PIC S999 SIGN LEADING SEPARATE
                   SOURCE WS-S.
           03  COLUMN PLUS 1 PIC X VALUE "|".
           03  COLUMN PLUS 1 PIC -ZZ9.99 SOURCE WS-E.
           03  COLUMN PLUS 1 PIC X VALUE "|".
           03  COLUMN PLUS 1 VALUE "ABC".
           03  COLUMN PLUS 1 PIC X VALUE "|".
       01  DET3 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(4) VALUE "PQ".
           03  COLUMN PLUS 1 PIC X VALUE "|".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-J.
           GENERATE DET1.
           GENERATE DET2.
           GENERATE DET3.
           TERMINATE R-J.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:24) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM L1C03J.
      *>--- test
      *> id: pb1221_report_keyword_prefixes
      *> rules: [SR-13.18.14.3-1, SR-13.18.14.3-4, SR-13.18.14.3-5, SR-13.18.53.3-1, FMT-13.18.35.2, FMT-13.18.53.2, 2002-SR-13.16.33.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1221 - every keyword prefix the LINE, COLUMN and
      *> SOURCE formats PRINT is accepted and places its item exactly
      *> as the bare word does (the complement is refused: negatives
      *> pb1221-column-are-singular, pb1221-line-prefix-not-printed
      *> and ReportClauseKeywordPrefixTests).
      *>
      *> LINE (13.18.35.2 Format 1, rendered): the prefix is the brace
      *> {LINE NUMBER IS | LINE NUMBERS ARE | LINES ARE}; NUMBER,
      *> NUMBERS, IS and ARE are not underlined (optional words).
      *>   cite.py: OK  13.18.35.2 (General formats) "NUMBERS"
      *> "LINE and LINES are synonyms."
      *>   cite.py: OK  13.18.35.3 2)  (Syntax rules)
      *> COLUMN (13.18.14.2 Format 1, rendered): {COLUMN NUMBER |
      *> COLUMN NUMBERS | COLUMNS | COL NUMBER | COL NUMBERS | COLS}
      *> {LEFT | CENTER | RIGHT} [IS | ARE], with
      *> "The keyword ARE may be specified only if COLUMNS, COLS, or
      *> NUMBERS is specified."  cite.py: OK  13.18.14.3 4)
      *> "The keyword IS shall not be specified if COLUMNS, COLS, or
      *> NUMBERS is specified."  cite.py: OK  13.18.14.3 5)
      *> SOURCE (13.18.53.2): {SOURCE IS | SOURCES ARE}.
      *> "SOURCE and SOURCES are synonyms."
      *>   cite.py: OK  13.18.53.3 1)  (Syntax rules)
      *> Edition: the LINES / NUMBERS / ARE / COL / COLS / COLUMNS /
      *> SOURCES spellings and the alignment word are COBOL-2002
      *> (COBOL-85 printed only LINE NUMBER IS, COLUMN NUMBER IS and
      *> SOURCE IS), so this golden runs at 2002.
      *>
      *> DERIVATION. The report is not divided into pages, so every
      *> LINE clause is relative; the first line is LINE-COUNTER 0
      *> + 1 (cite.py: OK 13.18.35.4 5) c)), each next one + 1
      *> (cite.py: OK 13.18.35.4 7)).
      *>   L1: COLUMN NUMBERS ARE 1 "A"; COLS ARE 3 "B"; COLUMNS
      *>       RIGHT ARE 6 "CD" - RIGHT: leftmost = 6 - 2 + 1 = 5;
      *>       COL NUMBERS LEFT ARE 8 "E"; COL NUMBER CENTER IS 11
      *>       "FGH" - CENTER, odd size 3: leftmost = 11 - 1 = 10;
      *>       COLUMN IS 14 "I"; COL NUMBER 16 "J" (cite.py: OK
      *>       13.18.14.4 6) c) and 6) d)) -> "A B CD E FGH I J".
      *>   L2: SOURCES ARE WS-A at 1, SOURCE IS WS-B at 5
      *>       -> "XYZ UVW".
      *>   L3..L8: LINE ARE, LINE IS, LINE NUMBER, LINE NUMBER IS,
      *>       LINES, LINE NUMBERS, one letter each at columns 2..7
      *>       (COLUMN NUMBER IS, COLUMN, COLUMNS, COLS, COLUMN,
      *>       COLUMN) -> " K", "  L", "   M", "    N", "     O",
      *>       "      P".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1221P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1221p.txt".
           SELECT CHK ASSIGN TO "pb1221p.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-K.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(3)  VALUE "XYZ".
       01  WS-B    PIC X(3)  VALUE "UVW".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-K.
       01  DET1 TYPE DE.
           02  LINE NUMBERS ARE PLUS 1.
               03  COLUMN NUMBERS ARE 1 PIC X VALUE "A".
               03  COLS ARE 3 PIC X VALUE "B".
               03  COLUMNS RIGHT ARE 6 PIC XX VALUE "CD".
               03  COL NUMBERS LEFT ARE 8 PIC X VALUE "E".
               03  COL NUMBER CENTER IS 11 PIC XXX VALUE "FGH".
               03  COLUMN IS 14 PIC X VALUE "I".
               03  COL NUMBER 16 PIC X VALUE "J".
           02  LINES ARE PLUS 1.
               03  COLUMN 1 PIC X(3) SOURCES ARE WS-A.
               03  COLUMN 5 PIC X(3) SOURCE IS WS-B.
           02  LINE ARE PLUS 1.
               03  COLUMN NUMBER IS 2 PIC X VALUE "K".
           02  LINE IS PLUS 1.
               03  COLUMN 3 PIC X VALUE "L".
           02  LINE NUMBER PLUS 1.
               03  COLUMNS 4 PIC X VALUE "M".
           02  LINE NUMBER IS PLUS 1.
               03  COLS 5 PIC X VALUE "N".
           02  LINES PLUS 1.
               03  COLUMN 6 PIC X VALUE "O".
           02  LINE NUMBERS PLUS 1.
               03  COLUMN 7 PIC X VALUE "P".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-K.
           GENERATE DET1.
           TERMINATE R-K.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:16) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1221P.
      *>--- test
      *> id: pb1221-column-are-singular
      *> rules: [SR-13.18.14.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB1221. ISO/IEC 1989:2023 13.18.14.3 SR4: "The keyword
      *> ARE may be specified only if COLUMNS, COLS, or NUMBERS is
      *> specified." (cite.py: OK 13.18.14.3 4)). COLUMN ARE 5 writes
      *> ARE after the SINGULAR spelling, so the clause is not COBOL;
      *> the parser refuses it (COBOL0001), as it refuses COLUMNS IS
      *> (SR5) and COLS NUMBER (the printed spelling brace). The
      *> positive twin is
      *> conformance:cases/13.18.14-COLUMN/pb1221_report_keyword_prefixes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1221NC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1221nc.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN ARE 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
      *>--- test
      *> id: pb5251_group_indicate_items_out_of_column_order
      *> rules: [SR-13.18.14.3-7, GR-13.18.28.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5251. §2023:13.18.14.3 SR7: absolute items "not in
      *> increasing numerical order shall be subject to a different
      *> PRESENT WHEN clause", and a GROUP INDICATE clause "has the
      *> same effect as a PRESENT WHEN clause" (§2023:13.18.28.4 GR1;
      *> §2002:13.16.26.3 GR1). The two GROUP INDICATE items below,
      *> COLUMN 10 written before COLUMN 1, are each subject to their
      *> own such clause, so the program is legal from COBOL-2002; at
      *> 85 the same line is refused
      *> (pb5251_group_indicate_out_of_order_refused_at_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5251A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5251AR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 10 PIC X(3) VALUE "AAA" GROUP INDICATE.
           05  COLUMN 1 PIC X(3) VALUE "BBB" GROUP INDICATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5251A.
