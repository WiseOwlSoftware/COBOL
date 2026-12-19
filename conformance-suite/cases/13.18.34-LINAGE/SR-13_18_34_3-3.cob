      *>--- conformance-case
      *> id: SR-13_18_34_3-3
      *> rules: [SR-13.18.34.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.34.3 SR3 (LINAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINFOOT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES WITH FOOTING AT 10.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE LINAGE-COUNTER OF PRT-FILE TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC=" WS-LC-E
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 2 LINES
           MOVE LINAGE-COUNTER OF PRT-FILE TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC=" WS-LC-E
           CLOSE PRT-FILE
           STOP RUN.
