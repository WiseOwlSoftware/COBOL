      *>--- conformance-case
      *> id: 1985-SR-XIII_3_15_3-4
      *> rules: [1985-SR-XIII.3.15.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: absolute-lines-ascending-then-relative-85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR4: "successive absolute LINE NUMBER
      *> clauses must specify integers that are in ascending order."
      *> The third line, 7, is below the second, 9, and above the
      *> first, 5. Fails if only the first two clauses are compared, or
      *> each one with the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNDSC85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "LNDSC85.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC ZZ9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 999 LINES.
       01  DTL TYPE IS DETAIL.
           05  LINE NUMBER IS 5.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
           05  LINE NUMBER IS 9.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
<<         05  LINE NUMBER IS 7.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
       01  DTL-LAST TYPE IS DETAIL.
           05  LINE NUMBER IS 999.
               10  COLUMN 1 PIC X(4) VALUE "LAST".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "AFTER THE FIRST DETAIL  " WS-LC.
           GENERATE DTL-LAST.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "AFTER THE SECOND DETAIL " WS-LC.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
