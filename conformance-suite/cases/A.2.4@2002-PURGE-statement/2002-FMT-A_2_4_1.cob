      *>--- conformance-case
      *> id: 2002-FMT-A_2_4_1
      *> rules: [2002-FMT-A.2.4.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.4.1 (PURGE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> A.1.2.2 SR8: 'If none of the optional clauses of the CD entry
      *> is specified, a level 01 data description entry shall follow
      *> the CD entry.' OUT-CD has none; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PURGETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-CD-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               PURGE OUT-CD
           END-IF
           DISPLAY "PURGE COMPILED"
           STOP RUN.
