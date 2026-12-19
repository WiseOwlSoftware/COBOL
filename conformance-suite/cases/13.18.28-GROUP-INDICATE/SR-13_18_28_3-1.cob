      *>--- conformance-case
      *> id: SR-13_18_28_3-1
      *> rules: [SR-13.18.28.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.28.3 SR1 (GROUP INDICATE clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPIND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOUT.TXT"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWOUT.TXT"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(3).
       01  WS-NUM  PIC 9(3).
       01  WS-EOF  PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) SOURCE WS-NAME GROUP INDICATE.
           05 COLUMN 5 PIC 9(3) SOURCE WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "ABC" TO WS-NAME
           MOVE 1 TO WS-NUM
           GENERATE DET
           MOVE 2 TO WS-NUM
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY "[" IN-REC(1:3) "]["
                               IN-REC(5:3) "]"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
