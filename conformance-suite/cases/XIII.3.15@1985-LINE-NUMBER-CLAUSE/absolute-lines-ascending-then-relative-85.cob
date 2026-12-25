      *>--- conformance-case
      *> id: absolute-lines-ascending-then-relative-85
      *> rules: [1985-SR-XIII.3.15.3-1, 1985-SR-XIII.3.15.3-3,
      *>    1985-SR-XIII.3.15.3-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR1: "Integer-1 and integer-2 must not
      *> exceed three significant digits in length." The second detail
      *> has integer-1 999, three digits, on a page of 999 lines.
      *> SR3: "all absolute LINE NUMBER clauses must precede all
      *> relative LINE NUMBER clauses", and SR4: "The integers need not
      *> be consecutive." The first detail has the lines 5, 9 and 12
      *> and then PLUS 1, so LINE-COUNTER is 13 after it. After the
      *> second it is 999.
      *> Fails if an absolute line of three digits is refused. It is
      *> the control of 1985-SR-XIII_3_15_3-3 and 1985-SR-XIII_3_15_3-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNASC85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "LNASC85.TXT".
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
           05  LINE NUMBER IS 12.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
           05  LINE NUMBER IS PLUS 1.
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
