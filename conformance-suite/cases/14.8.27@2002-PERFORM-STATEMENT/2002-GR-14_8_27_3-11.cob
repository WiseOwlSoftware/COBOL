      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-11
      *> rules: [2002-GR-14.8.27.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR11 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: When a nested PERFORM's execution passes through the
      *> exit of an active PERFORM, does the 2002 text require any
      *> observable outcome that a program could witness, or is no
      *> defined output possible? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFNEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM PARA-A
           DISPLAY "MAIN " WS-COUNT
           STOP RUN.
       PARA-A.
           DISPLAY "A-START"
           PERFORM PARA-B
           ADD 1 TO WS-COUNT
           DISPLAY "A-END".
       PARA-B.
           ADD 1 TO WS-COUNT
           DISPLAY "B".
