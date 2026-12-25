      *>--- conformance-case
      *> id: pb7608-report-synonym-spellings-2002
      *> rules: [2002-SR-13.16.33.2-2, 2002-FMT-13.16.33.1,
      *>    2002-SR-13.16.14.2-1, 2002-SR-13.16.15.2-1,
      *>    2002-SR-13.16.51.2-1, 2014-FMT-13.18.53.1,
      *>    2014-FMT-13.18.14.1, 2014-FMT-13.18.35.1,
      *>    2002-FMT-13.16.14.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7608 - a synonym of a report clause's keyword may be
      *> written wherever the other is, at 2002 (the 2023 twin is
      *> conformance:cases/13.18.35-LINE/pb7608-report-synonym-spellings).
      *> ISO/IEC 1989:2002 5.2.1 (§2023:5.3.2):
      *> "When syntax rules specify that a word is synonymous with, an
      *> abbreviation for, or equivalent to another word (or words),
      *> those words may be written interchangeably and have the same
      *> meaning." The synonym rules of ISO/IEC 1989:2002:
      *>   "LINE and LINES are synonyms." (13.16.33.2 SR2)
      *>   "COLUMN, COL, COLUMNS, and COLS are synonyms."
      *>     (13.16.14.2 SR1)
      *>   "CONTROL and CONTROLS are synonyms." (13.16.15.2 SR1)
      *>   "SOURCE and SOURCES are synonyms." (13.16.51.2 SR1)
      *> So LINES opens each alternative of the LINE brace {LINE NUMBER
      *> IS | LINE NUMBERS ARE | LINES ARE} (LINES NUMBER IS, LINES IS,
      *> LINES NUMBERS ARE), COLUMNS and COLS take NUMBER or NUMBERS
      *> (COLS NUMBER, COLUMNS NUMBERS ARE; ARE is admitted and IS is not
      *> after COLUMNS or COLS by 13.16.14.2 SR4 and SR5), and the
      *> crossed CONTROLS IS and SOURCE ARE are the other spellings of
      *> CONTROL IS and SOURCES ARE. A processor that refuses any of
      *> these spellings fails to translate. NUMBER, NUMBERS, IS and ARE
      *> keep the pairings the braces print: LINE NUMBER ARE is refused
      *> (conformance:cases/13.18.35-LINE/pb1221-line-prefix-not-printed).
      *> Every spelling has the same meaning as the one it stands for,
      *> so each line of the report is placed as its operands say; the
      *> layout of a report file on its medium is the implementor's, so
      *> no line of it is read back and the program shows only that the
      *> report was produced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7608S2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7608s2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-S.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC X     VALUE "K".
       01  WS-A    PIC X(3)  VALUE "XYZ".
       01  WS-B    PIC X(3)  VALUE "UVW".
       REPORT SECTION.
       RD  R-S CONTROLS IS WS-K.
       01  DET1 TYPE DE.
           02  LINES NUMBER IS PLUS 1.
               03  COLS NUMBER 1 PIC X VALUE "A".
               03  COLUMNS NUMBERS ARE 3 PIC X VALUE "B".
               03  COLS NUMBER RIGHT ARE 6 PIC XX VALUE "CD".
           02  LINES IS PLUS 1.
               03  COLUMN 1 PIC X(3) SOURCE ARE WS-A.
               03  COLUMN 5 PIC X(3) SOURCES IS WS-B.
           02  LINES NUMBERS ARE PLUS 1.
               03  COLUMNS NUMBER 2 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-S.
           GENERATE DET1.
           TERMINATE R-S.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
