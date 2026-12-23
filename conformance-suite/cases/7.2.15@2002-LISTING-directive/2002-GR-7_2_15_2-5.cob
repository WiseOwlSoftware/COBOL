      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-5
      *> rules: [2002-GR-7.2.15.2-5, 2014-FMT-7.3.16.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.15.2 GR5 (LISTING directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LISTING
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSTTST2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ALPHA".
       >>LISTING OFF
       01 WS-B PIC X(4) VALUE "BETA".
       >>LISTING ON
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
