      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-11-2
      *> rules: [2002-GR-A.1.2.3-11]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR11 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DEF-FILE ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  DEF-FILE.
       01  DEF-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10).
       01  IN-LEN-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC PIC X(87).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT DEF-FILE.
           MOVE
           "{""queues"":[{""name"":""Q1"",""messages"":["
               TO DEF-REC.
           WRITE DEF-REC.
           MOVE
           """HELLO"",""ABCDEFGHIJKLMNO""]}]}"
               TO DEF-REC.
           WRITE DEF-REC.
           CLOSE DEF-FILE.
           MOVE SPACES TO CDIN-REC.
           MOVE "Q1" TO IN-QUEUE.
           MOVE ALL "*" TO MSG.
           RECEIVE CDIN MESSAGE INTO MSG
               NO DATA
               DISPLAY "NO DATA".
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "1 [" MSG "] " IN-LEN-E.
           MOVE ALL "*" TO MSG.
           RECEIVE CDIN MESSAGE INTO MSG
               NO DATA
               DISPLAY "NO DATA".
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "2 [" MSG "] " IN-LEN-E.
           MOVE ALL "*" TO MSG.
           RECEIVE CDIN MESSAGE INTO MSG
               NO DATA
               DISPLAY "NO DATA".
           MOVE IN-LEN TO IN-LEN-E
           DISPLAY "3 [" MSG "] " IN-LEN-E.
           STOP RUN.
