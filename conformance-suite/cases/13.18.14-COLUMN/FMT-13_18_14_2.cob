      *>--- conformance-case
      *> id: FMT-13_18_14_2
      *> rules: [FMT-13.18.14.2]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.2 (COLUMN clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.14.3 SR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRULE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(80).
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN NUMBER LEFT IS 1 PIC X(3) VALUE "ABC".
           05  COL CENTER 10 PIC X(3) VALUE "MID".
           05  COLUMN RIGHT 20 PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           MOVE SPACES TO IN-REC
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
           END-READ
           DISPLAY "[" IN-REC(1:20) "]"
           CLOSE IN-FILE
           STOP RUN.
