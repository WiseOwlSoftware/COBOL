      *>--- conformance-case
      *> id: 2002-GR-A_1_2_4-p1
      *> rules: [2002-GR-A.1.2.4-p1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.4 p1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC XX.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NOSUCHQUEUE" TO IN-QUEUE
           ACCEPT CD-IN MESSAGE COUNT
           MOVE IN-STATUS TO WS-KEY
           IF WS-KEY = "00" OR WS-KEY = "20" OR WS-KEY (1:1) = "9"
               DISPLAY "STATUS POSSIBLE"
           ELSE
               DISPLAY "STATUS NOT IN TABLE"
           END-IF
           STOP RUN.
