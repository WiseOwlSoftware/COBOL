      *>--- conformance-case
      *> id: 1985-SR-XIII_3_15_3-3
      *> rules: [1985-SR-XIII.3.15.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: absolute-lines-ascending-then-relative-85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR3: "Within a given report group
      *> description entry, all absolute LINE NUMBER clauses must
      *> precede all relative LINE NUMBER clauses." The first clause is
      *> absolute, the second relative and the third absolute again.
      *> The lines 5, 6 and 9 are in ascending order (SR4). Fails if
      *> only the first LINE NUMBER clause is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNREL85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "LNREL85.TXT".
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
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
<<         05  LINE NUMBER IS 9.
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
