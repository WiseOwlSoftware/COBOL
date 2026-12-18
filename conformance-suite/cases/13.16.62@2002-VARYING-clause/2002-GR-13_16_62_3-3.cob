      *>--- conformance-case
      *> id: 2002-GR-13_16_62_3-3
      *> rules: [2002-GR-13.16.62.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.62.3 GR3 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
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
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY IN-REC (1:5)
           END-READ
           CLOSE IN-FILE
           STOP RUN.
