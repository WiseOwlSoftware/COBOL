      *>--- conformance-case
      *> id: report_group_format_2_levels_02_and_48_85
      *> rules: [1985-SR-XIII.3.9.3-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.9.3 SR3: "In format 2 the level-number may be any
      *> integer from 02 to 48 inclusive. In format 3 the level-number
      *> may be any integer from 02 to 49 inclusive." DET has two format
      *> 2 entries, which have a LINE clause and no PICTURE clause, at
      *> the levels 02 and 02, DET2 one at 48, and DET3 one at 17. The
      *> format 3 entries, the printable items, are at 03, 49 and 49, and
      *> in DET4 one is at 02.
      *> Each GENERATE prints its lines, so LINE-COUNTER is 2, 3, 4 and 5
      *> after them.
      *> Fails if one of the levels is refused, or if an entry is not
      *> taken for a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CRGL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r7crgl.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "B".
       01  DET2 TYPE DE.
           48  LINE PLUS 1.
               49  COLUMN 1 PIC X VALUE "C".
       01  DET3 TYPE DE.
           17  LINE PLUS 1.
               49  COLUMN 1 PIC X VALUE "D".
       01  DET4 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           MOVE LINE-COUNTER TO E.
           DISPLAY "LEVEL 02 " E.
           GENERATE DET2.
           MOVE LINE-COUNTER TO E.
           DISPLAY "LEVEL 48 " E.
           GENERATE DET3.
           MOVE LINE-COUNTER TO E.
           DISPLAY "LEVEL 17 " E.
           GENERATE DET4.
           MOVE LINE-COUNTER TO E.
           DISPLAY "ITEM 02  " E.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
