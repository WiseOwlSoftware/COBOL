      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-1
      *> rules: [2002-GR-14.8.3.3-1, 2014-GR-14.9.3.3-1,
      *>    2014-FMT-14.9.3.1, GR-14.9.3.4-1, 2002-SR-13.16.58.2-8,
      *>    2014-SR-13.18.60.2-9, SR-13.18.60.3-9, FMT-14.9.3.2, 2002-FMT-14.8.3.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.3.3 GR1 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: GR1:
      *> "If arithmetic-expression-1 does not evaluate to an integer,
      *> the result is rounded up to the next whole number." GR2: 0 or
      *> negative gives NULL. 0.4 is rounded up to 1; truncated or
      *> rounded to the nearest it is 0, NULL. By scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 N PIC 9V9 VALUE 0.4.
       01 BUF PIC X BASED.
       PROCEDURE DIVISION.
           ALLOCATE N * 1 CHARACTERS RETURNING PTR
           IF PTR = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "ALLOCATED"
              SET ADDRESS OF BUF TO PTR
              MOVE "A" TO BUF
              DISPLAY BUF
              FREE PTR
           END-IF
           STOP RUN.
