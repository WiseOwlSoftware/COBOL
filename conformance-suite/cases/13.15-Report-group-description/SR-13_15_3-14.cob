      *>--- conformance-case
      *> id: SR-13_15_3-14
      *> rules: [SR-13.15.3-14]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR14 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVALPIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWVALPIC.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWVALPIC.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 VALUE "ABC".
               10  COLUMN 4 VALUE "DE".
               10  COLUMN 6 VALUE "F".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END MOVE SPACES TO IN-REC
           END-READ
           PERFORM UNTIL IN-REC NOT = SPACES
               READ IN-FILE
                   AT END MOVE "EOF" TO IN-REC
               END-READ
           END-PERFORM
           DISPLAY "[" IN-REC(1:6) "]"
           CLOSE IN-FILE
           STOP RUN.
