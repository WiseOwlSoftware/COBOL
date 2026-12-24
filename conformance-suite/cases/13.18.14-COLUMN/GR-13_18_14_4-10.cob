      *>--- conformance-case
      *> id: GR-13_18_14_4-10
      *> rules: [GR-13.18.14.4-10]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and the report
      *>   writer logical record structure of that file is defined by
      *>   the implementor (§2023:13.4.5.4 GR4). The LINE SEQUENTIAL
      *>   organization does not change that. Without the file no
      *>   result depends on an unoccupied column.
      *> §2023:13.18.14.4 GR10 (COLUMN clause). An output test: the
      *> program translates and runs at 2023 and DISPLAYs the lines
      *> its .out holds, WiseOwl's record of the print line. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSPC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "COLSPC.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "COLSPC.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10).
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 3 PIC X(2) VALUE "AB".
           05  COLUMN 8 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           MOVE ALL "X" TO WS-REC
           READ IN-FILE INTO WS-REC
               AT END DISPLAY "NO RECORD"
           END-READ
           CLOSE IN-FILE
           DISPLAY WS-REC(3:2)
           DISPLAY WS-REC(8:1)
           IF WS-REC(1:2) = SPACES AND WS-REC(5:3) = SPACES
              AND WS-REC(9:2) = SPACES
               DISPLAY "FILLED"
           ELSE
               DISPLAY "NOT FILLED"
           END-IF
           STOP RUN.
