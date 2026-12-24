      *>--- conformance-case
      *> id: 2002-SR-13_16_51_2-5
      *> rules: [SR-13.18.53.3-5, 2002-SR-13.16.51.2-5]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.51.2 SR5 (SOURCE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.53.3 SR5 keeps the rule. Fails if ROUNDED is
      *> refused after an identifier: 1.25 is 1.3 with it and 1.2
      *> without.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SRCRND.DAT".
           SELECT IN-FILE ASSIGN TO "SRCRND.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9V99 VALUE 1.25.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS 1.
           05 COLUMN NUMBER IS 1 PIC 9.9 SOURCE IS WS-X ROUNDED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           DISPLAY IN-REC(1:3)
           CLOSE IN-FILE
           STOP RUN.
