      *>--- conformance-case
      *> id: 1985-SR-XIII_3_20_3-5
      *> rules: [1985-SR-XIII.3.20.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_20_3-5-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.3 SR5: in a control footing, page heading, page
      *> footing or report footing group, SOURCE clauses and USE
      *> statements shall not reference a group containing a control
      *> data item, an item subordinate to one, or a redefinition or
      *> renaming of part of one; in a page heading or footing they
      *> shall not reference a control data-name. The page heading has
      *> SOURCE WS-KEY, a control data-name. The control names another
      *> item. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPHK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "TYPHK.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X(3) VALUE "AAA".
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 18.
       01  TYPE IS PAGE HEADING.
           05  LINE 1.
<<             10  COLUMN 1 PIC X(3) SOURCE WS-KEY.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
