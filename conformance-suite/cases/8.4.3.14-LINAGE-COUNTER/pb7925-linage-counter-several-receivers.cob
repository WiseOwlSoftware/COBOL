      *>--- conformance-case
      *> id: pb7925-linage-counter-several-receivers
      *> rules: [GR-8.4.3.14.4-1, GR-14.9.25.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO §2023:8.4.3.14.4 GR1 (§1985:VII.1.3.7): LINAGE-COUNTER
      *> is an unsigned integer data item whose size is that of the
      *> page size. The page has 10 lines, so the item has two
      *> digits, and OPEN OUTPUT sets it to 1. A MOVE of it to an
      *> alphanumeric item stores "01" at the left, and a MOVE to
      *> several items stores in each what a MOVE to that item
      *> alone does (§2023:14.9.25.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7925PD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "PB7925PD".
       DATA DIVISION.
       FILE SECTION.
       FD  LF LINAGE IS 10 LINES.
       01  LREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  X PIC X(4).
       01  Y PIC X(4).
       PROCEDURE DIVISION.
       MAIN-1.
           OPEN OUTPUT LF.
           MOVE LINAGE-COUNTER TO X.
           DISPLAY "ONE  <" X ">".
           MOVE SPACES TO X.
           MOVE LINAGE-COUNTER TO X Y.
           DISPLAY "TWO  <" X "><" Y ">".
           CLOSE LF.
           STOP RUN.
