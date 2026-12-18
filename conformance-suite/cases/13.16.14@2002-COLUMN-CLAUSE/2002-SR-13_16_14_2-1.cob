      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-1
      *> rules: [2002-SR-13.16.14.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.2 SR1 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSYN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "COLSYN.TXT".
           SELECT IN-FILE ASSIGN TO "COLSYN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COL 1 PIC X VALUE "A".
           05 COLUMN 5 PIC X VALUE "B".
           05 COLS 10 PIC X VALUE "C".
           05 COLUMNS 15 PIC X VALUE "D".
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
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY FUNCTION TRIM(IN-REC TRAILING)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
