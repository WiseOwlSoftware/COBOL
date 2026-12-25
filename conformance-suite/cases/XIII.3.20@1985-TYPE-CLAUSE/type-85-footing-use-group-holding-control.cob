      *>--- conformance-case
      *> id: type-85-footing-use-group-holding-control
      *> rules: [1985-SR-XIII.3.20.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: type-85-footing-use-group-holding-control-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.3 SR5: in a control footing, page heading, page
      *> footing or report footing group, SOURCE clauses and USE
      *> statements shall not reference a group containing a control
      *> data item, an item subordinate to one, or a redefinition or
      *> renaming of part of one; in a page heading or footing they
      *> shall not reference a control data-name. The USE procedure of
      *> the control footing displays WS-CTL, the group containing the
      *> control. The control displays another item. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYUCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "TYUCF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CTL.
           05  WS-KEY.
               10  WS-KEY-A PIC X VALUE "A".
               10  WS-KEY-B PIC X VALUE "B".
           05  WS-KEY-X REDEFINES WS-KEY PIC XX.
       66  WS-REN RENAMES WS-KEY-A.
       01  WS-OTHER PIC XX VALUE "OK".
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 16 FOOTING 18.
       01  PHG TYPE IS PAGE HEADING.
           05  LINE 1.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
       01  CFG TYPE IS CONTROL FOOTING WS-KEY.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
       01  PFG TYPE IS PAGE FOOTING.
           05  LINE 19.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
       01  RFG TYPE IS REPORT FOOTING.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX SOURCE WS-OTHER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-S SECTION. USE BEFORE REPORTING CFG.
       U-P.
<<         DISPLAY WS-CTL.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
