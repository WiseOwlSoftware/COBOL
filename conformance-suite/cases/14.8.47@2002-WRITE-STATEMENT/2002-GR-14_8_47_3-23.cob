      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-23
      *> rules: [2002-GR-14.8.47.3-23, 2014-GR-14.9.47.3-24]
      *> accept: [2002, 2014]
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR23 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Write 3 leaves LINAGE-COUNTER 4, the footing start, so EOP
      *> occurs: control goes to imperative-statement-1 and NOT
      *> END-OF-PAGE is ignored. Output DISPLAYs unedited numerics; by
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
       01  D-OUT            PIC Z9.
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
           MOVE EOP-AT TO D-OUT
           DISPLAY "EOP AT WRITE " D-OUT
           MOVE EOP-CNT TO D-OUT
           DISPLAY "EOP COUNT " D-OUT
           MOVE NOT-CNT TO D-OUT
           DISPLAY "NOT EOP COUNT " D-OUT
           MOVE AFTER-CNT TO D-OUT
           DISPLAY "AFTER WRITE COUNT " D-OUT
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE GO TO EOP-PARA
               NOT AT END-OF-PAGE DISPLAY "NOT EOP"
           END-WRITE
           DISPLAY "NO TRANSFER".
       EOP-PARA.
           DISPLAY "TRANSFERRED"
           CLOSE PRT-FILE
           STOP RUN.
