      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-3
      *> rules: [2002-GR-A.2.3.3-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.3 GR3 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: In a program run without a configured message control
      *> system, what is observable after ENABLE INPUT TERMINAL with
      *> SYMBOLIC SOURCE 'TERM01'? For example, is the STATUS KEY value
      *> 00 or 21, or is that implementor-defined? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           SYMBOLIC SOURCE IS CD-SRC
           STATUS KEY IS CD-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO CD-QUEUE
           MOVE "TERM01" TO CD-SRC
           IF WS-FLAG = "Y"
               ENABLE INPUT TERMINAL CD-IN
           END-IF
           DISPLAY "SRC=" CD-SRC(1:6)
           DISPLAY "DONE"
           STOP RUN.
