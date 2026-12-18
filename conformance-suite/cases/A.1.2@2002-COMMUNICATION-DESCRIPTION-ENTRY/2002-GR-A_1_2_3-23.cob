      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-23
      *> rules: [2002-GR-A.1.2.3-23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR23 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Since the MCS is implementor-defined,
      *> what program-observable outcome, if any, distinguishes CD
      *> information supplied by the MCS from message text sent by the
      *> terminal? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDIOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA         PIC X(11).
       COMMUNICATION SECTION.
       CD  COMM-IO FOR I-O.
       01  COMM-REC.
           05  CD-MSG-DATE  PIC 9(6).
           05  CD-MSG-TIME  PIC 9(8).
           05  CD-TERM      PIC X(12).
           05  CD-TEXT-LEN  PIC 9(4).
           05  CD-END-KEY   PIC X.
           05  CD-STATUS    PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TERMINAL-001" TO CD-TERM
           MOVE 11 TO CD-TEXT-LEN
           MOVE "HELLO WORLD" TO MSG-AREA
           DISPLAY CD-TERM
           DISPLAY CD-TEXT-LEN
           DISPLAY MSG-AREA
           STOP RUN.
