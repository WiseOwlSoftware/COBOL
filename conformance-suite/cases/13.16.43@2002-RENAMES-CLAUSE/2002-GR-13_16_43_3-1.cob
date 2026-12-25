      *>--- conformance-case
      *> id: 2002-GR-13_16_43_3-1
      *> rules: [2002-GR-13.16.43.3-1, 2014-GR-13.18.45.3-1,
      *>    2014-FMT-13.18.45.1, GR-13.18.45.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.43.3 GR1 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FA  PIC X(3) VALUE "ABC".
           05  FB  PIC 9(3) VALUE 42.
       66  RB RENAMES FB.
       01  RB-E PIC ZZ9.
       01  FB-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE RB TO RB-E
           DISPLAY RB-E
           ADD 1 TO RB
           MOVE FB TO FB-E
           DISPLAY FB-E
           MOVE 7 TO FB
           MOVE RB TO RB-E
           DISPLAY RB-E
           STOP RUN.
