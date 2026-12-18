      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-23
      *> rules: [2002-GR-14.8.47.3-23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR23 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "EOPOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  PRT-REC          PIC X(20).
       WORKING-STORAGE SECTION.
       01  I                PIC 99 VALUE 0.
       01  EOP-AT           PIC 99 VALUE 0.
       01  EOP-CNT          PIC 99 VALUE 0.
       01  NOT-CNT          PIC 99 VALUE 0.
       01  AFTER-CNT        PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           PERFORM VARYING I FROM 1 BY 1
                   UNTIL I > 10 OR EOP-AT > 0
               MOVE "LINE" TO PRT-REC
               WRITE PRT-REC BEFORE ADVANCING 1 LINE
                   AT END-OF-PAGE
                       ADD 1 TO EOP-CNT
                       MOVE I TO EOP-AT
                   NOT AT END-OF-PAGE
                       ADD 1 TO NOT-CNT
               END-WRITE
               ADD 1 TO AFTER-CNT
           END-PERFORM
           CLOSE PRT-FILE
           DISPLAY "EOP AT WRITE " EOP-AT
           DISPLAY "EOP COUNT " EOP-CNT
           DISPLAY "NOT EOP COUNT " NOT-CNT
           DISPLAY "AFTER WRITE COUNT " AFTER-CNT
           STOP RUN.
