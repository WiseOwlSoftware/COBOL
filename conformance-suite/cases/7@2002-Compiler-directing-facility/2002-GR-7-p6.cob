      *>--- conformance-case
      *> id: 2002-GR-7-p6
      *> rules: [2002-GR-7-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 p6 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: At which stage do the implementor's >>LISTING/>>PAGE
      *> actions take place, and does that choice have any observable
      *> effect a conforming program can test? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTRULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
       >>LISTING OFF
           ADD 3 TO WS-A
       >>LISTING ON
       >>PAGE
           DISPLAY "A=" WS-A
           DISPLAY "LISTING DONE"
           STOP RUN.
