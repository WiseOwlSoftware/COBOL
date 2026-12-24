      *>--- conformance-case
      *> id: FMT-13_18_28_2
      *> rules: [FMT-13.18.28.2, DOC-A.4.11-9]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and that file's report writer logical record structure is the implementor's (§2023:13.4.5.4 GR4).
      *> §2023:13.18.28.2 (GROUP INDICATE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPIND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GRPIND.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "GRPIND.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-DEPT PIC X.
       01  WS-ITEM PIC 9.
       01  WS-EOF  PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-DEPT.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X SOURCE WS-DEPT GROUP INDICATE.
           05 COLUMN 3 PIC 9 SOURCE WS-ITEM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-DEPT
           MOVE 1 TO WS-ITEM
           GENERATE DET
           MOVE 2 TO WS-ITEM
           GENERATE DET
           MOVE "B" TO WS-DEPT
           MOVE 3 TO WS-ITEM
           GENERATE DET
           MOVE 4 TO WS-ITEM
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
                           DISPLAY "[" IN-REC(1:3) "]"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
