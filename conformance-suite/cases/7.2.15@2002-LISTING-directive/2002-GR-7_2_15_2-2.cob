      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-2
      *> rules: [2002-GR-7.2.15.2-2, 2014-GR-7.3.16.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the default directive shows in a source
      *> listing only, and "Whether the compiler produces a source
      *> listing is implementor defined" (§2002:7.2.15.2 GR1). The
      *> output of the run does not depend on the rule.
      *> §2002:7.2.15.2 GR2 (LISTING directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: Whether the compiler produces a source
      *> listing is implementor defined. GR2: The default LISTING
      *> directive is '>>LISTING ON'; what the text leaves to the
      *> implementor, which this test does not show: GR1: 'Whether the
      *> compiler produces a source listing is implementor defined. If
      *> the compiler does not produce a source listing, the LISTING
      *> directive shall be ignored.' Whether any listing exists is left
      *> open, and a run never shows it; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 12.
       01 WS-B PIC 9(3) VALUE 30.
       >>LISTING OFF
       01 WS-C PIC 9(3) VALUE 0.
       >>LISTING ON
       01 WS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD WS-A WS-B GIVING WS-C
           MOVE WS-C TO WS-E
           DISPLAY "SUM " WS-E
           DISPLAY "LISTING OK"
           STOP RUN.
