      *>--- conformance-case
      *> id: SR-13_15_3-13
      *> rules: [SR-13.15.3-13]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR13 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCOLVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWCOLVAL.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWCOLVAL.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(3) VALUE 42.
       01  WS-EOF PIC X VALUE "N".
       01  WS-DONE PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 3 PIC X(5) VALUE "HELLO".
           05  COLUMN 10 PIC 9(3) SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y" OR WS-DONE = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           MOVE "Y" TO WS-DONE
                           DISPLAY "[" IN-REC(1:12) "]"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
