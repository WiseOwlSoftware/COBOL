      *>--- conformance-case
      *> id: pb1221_report_keyword_prefixes
      *> rules: [SR-13.18.14.3-1, SR-13.18.14.3-4, SR-13.18.14.3-5,
      *>    SR-13.18.53.3-1, FMT-13.18.35.2, FMT-13.18.53.2,
      *>    2002-SR-13.16.33.2-2, 2002-SR-13.16.14.2-4,
      *>    2002-FMT-13.16.33.1, 2002-SR-13.16.51.2-1,
      *>    2014-SR-13.18.14.2-4, 2014-SR-13.18.14.2-5,
      *>    2014-SR-13.18.35.2-2, 2014-SR-13.18.53.2-1,
      *>    2014-FMT-13.18.14.1, 2014-FMT-13.18.35.1, FMT-13.18.14.2,
      *>    2002-SR-13.16.14.2-5, SR-13.18.35.3-2, 2002-FMT-13.16.14.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB1221 - every keyword prefix the LINE, COLUMN and
      *> SOURCE formats PRINT is accepted (the spellings their synonym
      *> rules add are pb7608-report-synonym-spellings; the complement
      *> is refused: negatives pb1221-column-are-singular,
      *> pb1221-line-prefix-not-printed and
      *> ReportClauseKeywordPrefixTests).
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
      *> The program shows that the report was produced: the layout of a
      *> report file on its medium (line separators, padding) is the
      *> implementor's, so no line of it is read back. A processor that
      *> refuses any prefix spelling fails to translate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1221P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1221p.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-K.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC X(3)  VALUE "XYZ".
       01  WS-B    PIC X(3)  VALUE "UVW".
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
           DISPLAY "DONE".
           STOP RUN.
