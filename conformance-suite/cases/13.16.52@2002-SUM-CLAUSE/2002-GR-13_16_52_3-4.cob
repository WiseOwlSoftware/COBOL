      *>--- conformance-case
      *> id: 2002-GR-13_16_52_3-4
      *> rules: [2002-GR-13.16.52.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.52.3 GR4 (SUM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMCOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMRPT".
           SELECT IN-FILE ASSIGN TO "SUMRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS SUM-REPORT.
       FD  IN-FILE.
       01  IN-REC              PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-AMT              PIC 99.
       01  WS-EOF              PIC X VALUE "N".
       01  WS-CNT              PIC 99.
       01  WS-JUNK             PIC X(80).
       01  WS-REST             PIC X(80).
       REPORT SECTION.
       RD  SUM-REPORT
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  DET-AMT COLUMN 1 PIC 99 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 2.
           05  COLUMN 1 PIC X(7) VALUE "TOTAL=[".
           05  COLUMN 8 PIC ZZ9 SUM DET-AMT.
           05  COLUMN 11 PIC X VALUE "]".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE SUM-REPORT
           MOVE 5 TO WS-AMT
           GENERATE DET-LINE
           MOVE 7 TO WS-AMT
           GENERATE DET-LINE
           MOVE 30 TO WS-AMT
           GENERATE DET-LINE
           TERMINATE SUM-REPORT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       PERFORM CHECK-LINE
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           DISPLAY "DONE"
           STOP RUN.
       CHECK-LINE.
           MOVE 0 TO WS-CNT
           INSPECT IN-REC TALLYING WS-CNT FOR ALL "TOTAL=["
           IF WS-CNT > 0
               MOVE SPACES TO WS-JUNK WS-REST
               UNSTRING IN-REC DELIMITED BY "TOTAL="
                   INTO WS-JUNK WS-REST
               END-UNSTRING
               DISPLAY WS-REST(1:5)
           END-IF.
