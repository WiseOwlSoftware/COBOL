      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-2
      *> rules: [2002-GR-A.2.5.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.3 GR2 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With no messages queued by the message control system
      *> for the terminal named in SYMBOLIC TERMINAL, must RECEIVE ...
      *> NO DATA on an I-O CD run its NO DATA phrase, or is this left to
      *> the implementor's MCS? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVSRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG     PIC X VALUE "N".
       01  WS-MSG      PIC X(80).
       COMMUNICATION SECTION.
       CD  IOCD FOR I-O.
       01  IO-REC.
           05  IO-DATE     PIC 9(6).
           05  IO-TIME     PIC 9(8).
           05  IO-TERM     PIC X(12).
           05  IO-LEN      PIC 9(4).
           05  IO-ENDK     PIC X.
           05  IO-STAT     PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERM01" TO IO-TERM
           IF WS-FLAG = "Y"
               PERFORM RECV-PARA
           END-IF
           DISPLAY "SOURCE=" IO-TERM(1:6)
           STOP RUN.
       RECV-PARA.
           RECEIVE IOCD MESSAGE INTO WS-MSG
               NO DATA DISPLAY "NO DATA"
           END-RECEIVE.
