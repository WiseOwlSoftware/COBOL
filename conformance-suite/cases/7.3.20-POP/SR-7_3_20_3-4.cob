      *>--- conformance-case
      *> id: SR-7_3_20_3-4
      *> rules: [SR-7.3.20.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.20.3 SR4 (POP directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.3.20.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>PUSH TURN
           ADD 1 TO WS-N
           >>POP TURN
           PERFORM 2 TIMES
               ADD 1 TO WS-N
               MOVE WS-N TO WS-N-E
               DISPLAY "ITER " WS-N-E
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
