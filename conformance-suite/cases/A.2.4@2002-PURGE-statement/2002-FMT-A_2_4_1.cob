      *>--- conformance-case
      *> id: 2002-FMT-A_2_4_1
      *> rules: [2002-FMT-A.2.4.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.4.1 (PURGE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PURGETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               PURGE OUT-CD
           END-IF
           DISPLAY "PURGE COMPILED"
           STOP RUN.
