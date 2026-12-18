      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-1
      *> rules: [2002-GR-A.1.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Without an MCS, what observable
      *> program behavior does the 2002 text tie to this rule, so a
      *> compiler that took CD info from the terminal message would
      *> visibly differ? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINFO.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           MESSAGE COUNT IS CD-COUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "INQUEUE" TO CD-QUEUE
           MOVE 42 TO CD-COUNT
           DISPLAY "[" CD-QUEUE "]"
           DISPLAY CD-COUNT
           STOP RUN.
