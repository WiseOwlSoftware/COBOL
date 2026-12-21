      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-29
      *> rules: [2002-GR-A.1.2.3-29]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR29 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: What observable behaviour, if any,
      *> does the 2002 text require when an MCS schedules a program
      *> whose CD lacks INITIAL, given it declares the results
      *> undefined? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINIT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INITIAL INPUT.
       01  CD-IN-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CD INITIAL ACCEPTED".
           STOP RUN.
