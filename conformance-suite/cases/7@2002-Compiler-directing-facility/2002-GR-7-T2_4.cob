      *>--- conformance-case
      *> id: 2002-GR-7-T2_4
      *> rules: [2002-GR-7-T2.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 4 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: What observable program behaviour, if
      *> any, does the 2002 standard tie to FLAG-85 being processed at
      *> the compilation stage rather than at text manipulation? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>FLAG-85 ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAG85T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 12.
       01 WS-B PIC 9(2) VALUE 30.
       01 WS-C PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           ADD WS-A WS-B GIVING WS-C
           DISPLAY "SUM " WS-C
           DISPLAY "FLAG-85 DONE"
           STOP RUN.
