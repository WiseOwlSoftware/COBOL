      *>--- conformance-case
      *> id: 2002-GR-A-p1
      *> rules: [2002-GR-A-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A p1 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. UNDECIDED: the confirmation pass
      *> asked whether the text decides the outcome: Does this
      *> introductory description of the communications facility impose
      *> any testable requirement on a conforming implementation, such
      *> as acceptance of a COMMUNICATION SECTION or behaviour with or
      *> without an MCS? Or is it purely informative, so that no program
      *> can witness it? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJKL" TO IN-QUEUE
           MOVE 42 TO IN-COUNT
           DISPLAY IN-QUEUE
           DISPLAY IN-COUNT
           STOP RUN.
