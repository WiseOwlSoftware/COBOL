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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: for the first occurrence
      *> arithmetic-expression-1 is moved to data-name-1, for later ones
      *> arithmetic-expression-2 is added: columns 1,3,5 print
      *> TBL-V(2),(4),(6), giving 2 4 6; what the text leaves to the
      *> implementor, which this test does not show: The report writer
      *> positions lines through vertical advancing, which B.3 makes
      *> dependent on the device. How a line and its advancing are
      *> stored in a disk file is left open, so a SEQUENTIAL read may
      *> not return the line (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-21); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 10 CHARACTERS
           REPORT IS RPT.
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
           DISPLAY "GENERATED"
           STOP RUN.
