      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-3
      *> rules: [2002-GR-7.2.15.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.15.2 GR3 (LISTING directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since GR3 governs only the content of the compilation
      *> listing, what observable program outcome could show whether a
      *> suppressed LISTING directive line was listed? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       >>LISTING OFF
           ADD 5 TO WS-COUNT
           DISPLAY "SUPPRESSED PART RAN"
       >>LISTING ON
           ADD 3 TO WS-COUNT
           DISPLAY "COUNT=" WS-COUNT
           STOP RUN.
