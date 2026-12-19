      *>--- conformance-case
      *> id: SR-13_18_14_3-3
      *> rules: [SR-13.18.14.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.14.3 SR3 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRULE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "COLRPT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "COLRPT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 10.
       01  DET TYPE DETAIL.
           05 LINE 1.
              10 COLUMN 1 PIC X(3) VALUE "ABC".
              10 COLUMN 6 PIC X(2) VALUE "DE".
           05 LINE 2 COLUMN 3 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
              READ IN-FILE
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END PERFORM CHECK-REC
              END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
       CHECK-REC.
           MOVE 0 TO WS-I
           INSPECT IN-REC TALLYING WS-I
              FOR CHARACTERS BEFORE INITIAL "ABC"
           IF WS-I < 34
              DISPLAY "[" IN-REC(WS-I + 1:7) "]"
           ELSE
              IF IN-REC(3:1) = "Z"
                 DISPLAY "[" IN-REC(1:3) "]"
              END-IF
           END-IF.
