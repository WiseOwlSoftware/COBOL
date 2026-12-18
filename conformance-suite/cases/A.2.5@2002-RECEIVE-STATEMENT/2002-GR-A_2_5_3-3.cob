      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-3
      *> rules: [2002-GR-A.2.5.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.3 GR3 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any way for a program to
      *> make a message available in the queue named in an input CD, for
      *> example by linking a SEND destination to a RECEIVE queue, so a
      *> RECEIVE surely transfers data? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVFILL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AREA       PIC X(20).
       01 WS-N          PIC 9(4) VALUE 0.
       01 WS-NODATA     PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           TEXT LENGTH IS CD-LEN
           END KEY IS CD-EKI
           STATUS KEY IS CD-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "*" TO WS-AREA
           MOVE "QUEUE1" TO CD-QUEUE
           RECEIVE CD-IN MESSAGE INTO WS-AREA
               NO DATA MOVE "Y" TO WS-NODATA
           END-RECEIVE
           IF WS-NODATA = "Y"
               MOVE 0 TO WS-N
           ELSE
               MOVE CD-LEN TO WS-N
           END-IF
           IF WS-N < 20
               IF WS-AREA (WS-N + 1:) = ALL "*"
                   DISPLAY "TAIL KEPT"
               ELSE
                   DISPLAY "TAIL FILLED"
               END-IF
           ELSE
               DISPLAY "TAIL KEPT"
           END-IF
           STOP RUN.
