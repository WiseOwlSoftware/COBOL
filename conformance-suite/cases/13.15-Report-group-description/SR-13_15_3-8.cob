      *>--- conformance-case
      *> id: SR-13_15_3-8
      *> rules: [SR-13.15.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR8 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWLINE.TXT"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWLINE.TXT"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "ALPHA".
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
              READ IN-FILE
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END
                    IF IN-REC NOT = SPACES
                       DISPLAY FUNCTION TRIM(IN-REC)
                    END-IF
              END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
