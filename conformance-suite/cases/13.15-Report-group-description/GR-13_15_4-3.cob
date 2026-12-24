      *>--- conformance-case
      *> id: GR-13_15_4-3
      *> rules: [GR-13.15.4-3, GR-13.8.6.2.3-p1, GR-13.8.5-p1]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.4 GR3 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTREP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTREP.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RPTREP.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 4 7 PIC X(2) VALUE "AB".
           05 COLUMN 10 PIC X VALUE "Z".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE SPACES TO IN-REC
           OPEN INPUT IN-FILE
           READ IN-FILE
           CLOSE IN-FILE
           DISPLAY "[" IN-REC(1:10) "]"
           STOP RUN.
