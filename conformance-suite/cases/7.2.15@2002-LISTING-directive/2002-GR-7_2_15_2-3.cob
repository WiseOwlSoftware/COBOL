      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-3
      *> rules: [2002-GR-7.2.15.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.15.2 GR3 (LISTING directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: "Each LISTING directive shall be listed, even
      *> if the listing is being suppressed" governs only the source
      *> listing, never the run's output; what the text leaves to the
      *> implementor, which this test does not show: GR1: "Whether the
      *> compiler produces a source listing is implementor defined. If
      *> the compiler does not produce a source listing, the LISTING
      *> directive shall be ignored." Whether a listing exists to obey
      *> GR3 is left open; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9(2) VALUE 0.
       01 WS-EDIT PIC Z9.
       PROCEDURE DIVISION.
       >>LISTING OFF
           ADD 5 TO WS-COUNT
           DISPLAY "SUPPRESSED PART RAN"
       >>LISTING OFF
       >>LISTING ON
           ADD 3 TO WS-COUNT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COUNT=" WS-EDIT
           STOP RUN.
