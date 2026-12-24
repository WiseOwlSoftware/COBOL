      *>--- conformance-case
      *> id: 2002-FMT-13_16_62_1
      *> rules: [2002-FMT-13.16.62.1, 2014-FMT-13.18.64.1]
      *> accept: [2002, 2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.62.1 (VARYING clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRPT.TXT".
           SELECT IN-FILE ASSIGN TO "VARYRPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE RECORD CONTAINS 10 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE RECORD CONTAINS 10 CHARACTERS.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 4 7 PIC 99
                   VARYING I FROM 2 BY 3
                   SOURCE I.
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
                           DISPLAY IN-REC(1:8)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
