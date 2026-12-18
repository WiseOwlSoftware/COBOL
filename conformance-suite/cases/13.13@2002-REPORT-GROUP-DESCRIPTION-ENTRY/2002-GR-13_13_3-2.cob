      *>--- conformance-case
      *> id: 2002-GR-13_13_3-2
      *> rules: [2002-GR-13.13.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.3 GR2 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: When a report file written by
      *> GENERATE is opened as INPUT through a different sequential FD
      *> with 20-character records, does each READ return exactly one
      *> printed report line, with no line or page control characters?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGCLAUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGOUT".
           SELECT IN-FILE ASSIGN TO "RGOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC          PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-NUM          PIC 9(4) VALUE 0.
       01  WS-TXT          PIC X(2) VALUE "AB".
       01  WS-AMT          PIC 9(3)V99 VALUE 12.50.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1  PIC 9(4) SOURCE WS-NUM BLANK WHEN ZERO.
           05 COLUMN 6  PIC X(5) JUSTIFIED RIGHT SOURCE WS-TXT.
           05 COLUMN 12 PIC ZZ9.99 SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE 7 TO WS-NUM
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           DISPLAY "[" IN-REC(1:17) "]"
           READ IN-FILE
           DISPLAY "[" IN-REC(1:17) "]"
           CLOSE IN-FILE
           STOP RUN.
