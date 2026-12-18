      *>--- conformance-case
      *> id: 2002-SR-13_16_12_2-2-legal
      *> rules: [2002-SR-13.16.12.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.2 SR2 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODECLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTCODE.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RPTCODE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 40 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 40 CHARACTERS.
       01  IN-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC X(2) VALUE "AB".
       01  WS-TEXT PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT
           CODE IS WS-CODE
           PAGE LIMIT IS 10 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 5 PIC X(5) SOURCE WS-TEXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XY" TO WS-CODE
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY IN-REC(1:2)
           END-READ
           CLOSE IN-FILE
           STOP RUN.
