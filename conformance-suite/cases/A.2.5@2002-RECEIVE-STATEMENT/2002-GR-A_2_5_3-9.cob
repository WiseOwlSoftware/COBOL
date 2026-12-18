      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-9
      *> rules: [2002-GR-A.2.5.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.3 GR9 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text give any way for a program alone to
      *> place a message of known segment size in queue TESTQ, so that
      *> RECEIVE SEGMENT is sure to transfer data, or is queue content
      *> left to the MCS? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVSEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AREA PIC X(10) VALUE ALL "*".
       01 WS-N    PIC 9(4) VALUE 0.
       01 WS-OK   PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD INCD FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TESTQ" TO IN-QUEUE
           RECEIVE INCD SEGMENT INTO WS-AREA
               NO DATA
                   IF WS-AREA = ALL "*"
                       MOVE "Y" TO WS-OK
                   END-IF
               WITH DATA
                   MOVE IN-LEN TO WS-N
                   IF WS-N = 10
                       MOVE "Y" TO WS-OK
                   ELSE
                       IF WS-N < 10
                           IF WS-AREA (WS-N + 1:) = ALL "*"
                               MOVE "Y" TO WS-OK
                           END-IF
                       END-IF
                   END-IF
           END-RECEIVE
           IF WS-OK = "Y"
               DISPLAY "TAIL UNCHANGED"
           ELSE
               DISPLAY "TAIL CHANGED"
           END-IF
           STOP RUN.
