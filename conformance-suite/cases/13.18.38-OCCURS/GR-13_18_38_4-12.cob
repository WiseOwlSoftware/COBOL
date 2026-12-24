      *>--- conformance-case
      *> id: GR-13_18_38_4-12
      *> rules: [GR-13.18.38.4-12, SR-8.10-T3.20]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and that file's report writer logical record structure is the implementor's (§2023:13.4.5.4 GR4).
      *> §2023:13.18.38.4 GR12 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "STEPRPT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "STEPRPT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "AB"
               OCCURS 3 TIMES STEP 4.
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
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY "[" IN-REC(1:12) "]"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
