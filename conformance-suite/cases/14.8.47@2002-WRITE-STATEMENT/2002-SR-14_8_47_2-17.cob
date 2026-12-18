      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-17
      *> rules: [2002-SR-14.8.47.2-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR17 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE "HEADING LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           DISPLAY "STATUS " WS-STAT
           MOVE "DETAIL LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   DISPLAY "EOP"
               NOT AT END-OF-PAGE
                   DISPLAY "NOT EOP"
           END-WRITE
           DISPLAY "STATUS " WS-STAT
           CLOSE PRT-FILE
           STOP RUN.
