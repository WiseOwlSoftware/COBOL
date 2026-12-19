      *>--- conformance-case
      *> id: SR-13_18_14_3-8
      *> rules: [SR-13.18.14.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.14.3 SR8 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWOVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOVL.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWOVL.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  W-FLAG PIC 9 VALUE 0.
       01  W-EOF  PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 3 PIC X(3) VALUE "AAA"
                 PRESENT WHEN W-FLAG = 1.
           05 COLUMN 3 PIC X(3) VALUE "BBB"
                 PRESENT WHEN W-FLAG = 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO W-FLAG
           GENERATE DET
           MOVE 2 TO W-FLAG
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL W-EOF = 1
              MOVE SPACES TO IN-REC
              READ IN-FILE
                 AT END MOVE 1 TO W-EOF
                 NOT AT END
                    IF IN-REC NOT = SPACES
                       DISPLAY "[" IN-REC(1:5) "]"
                    END-IF
              END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
