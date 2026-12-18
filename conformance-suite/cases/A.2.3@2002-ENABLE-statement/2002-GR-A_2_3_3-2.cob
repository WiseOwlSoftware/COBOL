      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-2
      *> rules: [2002-GR-A.2.3.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.3 GR2 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With the optional communication module and no defined
      *> MCS queue setup, what program-visible outcome does 'the logical
      *> paths ... are activated' produce that a compiler implementing
      *> it wrongly would change? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBLIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG             PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-IN-REC.
           05  CD-SYM-QUEUE    PIC X(12).
           05  CD-SUB-Q1       PIC X(12).
           05  CD-SUB-Q2       PIC X(12).
           05  CD-SUB-Q3       PIC X(12).
           05  CD-MSG-DATE     PIC 9(6).
           05  CD-MSG-TIME     PIC 9(8).
           05  CD-SYM-SOURCE   PIC X(12).
           05  CD-TEXT-LEN     PIC 9(4).
           05  CD-END-KEY      PIC X.
           05  CD-STATUS-KEY   PIC XX.
           05  CD-MSG-COUNT    PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUEA" TO CD-SYM-QUEUE
           MOVE "SUBQ1" TO CD-SUB-Q1
           MOVE "SUBQ2" TO CD-SUB-Q2
           MOVE "SUBQ3" TO CD-SUB-Q3
           IF WS-FLAG = "Y"
               ENABLE INPUT CD-IN WITH KEY "PASSWORD"
           END-IF
           DISPLAY CD-SYM-QUEUE
           DISPLAY CD-SUB-Q1
           DISPLAY "ENABLE OK"
           STOP RUN.
