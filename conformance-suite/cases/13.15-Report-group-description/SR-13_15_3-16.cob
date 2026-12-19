      *>--- conformance-case
      *> id: SR-13_15_3-16
      *> rules: [SR-13.15.3-16]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR16 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PRWHEN.TXT"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "PRWHEN.TXT"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE REPORT IS RPT.
       FD IN-FILE.
       01 IN-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 9 VALUE 0.
       01 WS-EOF PIC 9 VALUE 0.
       REPORT SECTION.
       RD RPT.
       01 DET TYPE DETAIL.
          05 LINE PLUS 1 PRESENT WHEN WS-FLAG = 1.
             10 COLUMN 1 PIC X(3) VALUE "ONE".
          05 LINE PLUS 1 PRESENT WHEN WS-FLAG = 2.
             10 COLUMN 1 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-FLAG
           GENERATE DET
           MOVE 2 TO WS-FLAG
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = 1
             READ IN-FILE
               AT END MOVE 1 TO WS-EOF
               NOT AT END
                 IF IN-REC NOT = SPACES
                   DISPLAY FUNCTION TRIM(IN-REC)
                 END-IF
             END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
