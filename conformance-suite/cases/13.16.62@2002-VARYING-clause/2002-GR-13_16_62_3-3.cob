      *>--- conformance-case
      *> id: 2002-GR-13_16_62_3-3
      *> rules: [2002-GR-13.16.62.3-3, 2014-GR-13.18.64.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.62.3 GR3 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: GR3:
      *> for the first occurrence arithmetic-expression-1 is moved to
      *> data-name-1; for later ones arithmetic-expression-2 is added.
      *> The test never shows the printed line; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 10 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 10 CHARACTERS.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  TBL-AREA PIC X(9) VALUE "123456789".
       01  TBL REDEFINES TBL-AREA.
           05  TBL-V PIC 9 OCCURS 9 TIMES.
       01  EOF-SW PIC X VALUE "N".
       01  FOUND-SW PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9 SOURCE TBL-V (R-I)
               OCCURS 3 TIMES STEP 2
               VARYING R-I FROM 2 BY 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL EOF-SW = "Y" OR FOUND-SW = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           MOVE "Y" TO FOUND-SW
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           IF FOUND-SW = "Y"
               DISPLAY IN-REC (1:5)
           ELSE
               DISPLAY "NO LINE"
           END-IF
           STOP RUN.
