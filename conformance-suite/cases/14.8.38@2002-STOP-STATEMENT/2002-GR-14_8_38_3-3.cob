      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-3
      *> rules: [GR-14.9.42.4-3, 2002-GR-14.8.38.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.42.4 GR3 is the same rule in 2023. Fails if the
      *> phrase is refused, if the run goes on after the statement, or
      *> if it ends as in error.
      *> §2002:14.8.38.3 GR3 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 standard define any observable form
      *> (e.g. exit status value) by which the operating system
      *> indicates normal termination, or is its existence and form left
      *> wholly to the implementor/OS? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPNRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE 'N'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 'BEFORE STOP'
           MOVE 'Y' TO WS-FLAG
           IF WS-FLAG = 'Y'
               DISPLAY 'NORMAL TERMINATION REQUESTED'
               STOP RUN WITH NORMAL STATUS
           END-IF
           DISPLAY 'AFTER STOP'
           STOP RUN.
