      *>--- conformance-case
      *> id: GR-13_18_14_4-9
      *> rules: [GR-13.18.14.4-9]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.4 GR9 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPLUS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "COLPLUS.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "COLPLUS.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 3 PIC X(3) VALUE "ABC".
           05 COLUMN PLUS 2 PIC X(2) VALUE "DE".
           05 COLUMN PLUS 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY "[" IN-REC(1:12) "]"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
