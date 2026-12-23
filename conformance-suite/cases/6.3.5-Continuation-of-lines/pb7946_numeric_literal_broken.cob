      *>--- conformance-case
      *> id: pb7946_numeric_literal_broken
      *> rules: [SR-6.3.5-1, 1985-SR-IV.7.2.2-p1,
      *>    2002-SR-6.2.4-p2, 2014-SR-6.3.4-p2]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7946 - 6.3.4 of COBOL-2014 and 6.2.4 of COBOL-2002:
      *> "A COBOL word, literal, or picture character-string may be
      *> broken such that part of it appears on one or more subsequent
      *> lines"; COBOL-85 IV.7.2.2 has the same permission. 6.3.5 of
      *> COBOL-2023 has no such sentence: it indicates the continuation
      *> of an alphanumeric, a boolean and a national literal, and of
      *> nothing else.
      *> The breaks stand in the numeric literals 12.5 and -7, beside
      *> no two word characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7946N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S99V9 VALUE 12
      -    .5.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = 12.5 DISPLAY "first".
           MOVE -
      -    7 TO N.
           IF N = -7 DISPLAY "second".
           STOP RUN.
