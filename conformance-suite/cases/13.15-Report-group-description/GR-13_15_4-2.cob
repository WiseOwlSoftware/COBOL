      *>--- conformance-case
      *> id: GR-13_15_4-2
      *> rules: [GR-13.15.4-2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.4 GR2 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGCLS.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RGCLS.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-AMT  PIC 9(3)V99 VALUE 12.5.
       01  WS-ZERO PIC 9(3) VALUE 0.
       01  WS-NAME PIC X(2) VALUE "AB".
       01  WS-EOF  PIC X VALUE "N".
       01  WS-DONE PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC ZZ9.99 SOURCE WS-AMT.
           05 COLUMN 8 PIC 9(3) BLANK WHEN ZERO SOURCE WS-ZERO.
           05 COLUMN 12 PIC X(5) JUSTIFIED RIGHT SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y" OR WS-DONE = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY "[" IN-REC(1:16) "]"
                           MOVE "Y" TO WS-DONE
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
