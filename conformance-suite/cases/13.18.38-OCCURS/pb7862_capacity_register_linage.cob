      *>--- conformance-case
      *> id: pb7862_capacity_register_linage
      *> rules: [GR-13.18.38.4-15, 2014-GR-13.18.38.3-15,
      *>    SR-13.18.34.3-1, 2014-SR-13.18.34.2-1, GR-13.18.34.4-2,
      *>    2014-GR-13.18.34.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.4, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7862. LINAGE reads its data-names, each an
      *> elementary unsigned integer, and the CAPACITY register is one
      *> (2014 13.18.38.3 GR15, 2023 13.18.38.4 GR15). The page body
      *> has 2 lines, so LINAGE-COUNTER is 2, 1 and 2 after three
      *> WRITEs that each advance one line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "F.DAT"
           ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS CAP LINES.
       01 R PIC X(9).
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9.
       01 ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "A" TO R.
           PERFORM 3 TIMES
               WRITE R BEFORE ADVANCING 1 LINE
               MOVE LINAGE-COUNTER TO ED
               DISPLAY ED
           END-PERFORM.
           CLOSE F.
           STOP RUN.
