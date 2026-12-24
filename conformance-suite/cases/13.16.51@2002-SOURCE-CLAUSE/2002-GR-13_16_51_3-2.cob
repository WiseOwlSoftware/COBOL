      *>--- conformance-case
      *> id: 2002-GR-13_16_51_3-2
      *> rules: [2002-GR-13.16.51.3-2, 2014-GR-13.18.53.3-2]
      *> accept: [2002, 2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.51.3 GR2 (SOURCE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SRCRND.TXT".
           SELECT IN-FILE ASSIGN TO "SRCRND.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 10.
       01  EOF-FLAG PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9 SOURCE WS-A / 4 ROUNDED.
           05 COLUMN 3 PIC 9 SOURCE WS-A / 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ IN-FILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY IN-REC(1:3)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
