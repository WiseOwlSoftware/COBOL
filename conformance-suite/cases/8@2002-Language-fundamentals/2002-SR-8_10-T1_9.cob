      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_9
      *> rules: [2002-SR-8.10-T1.9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 9 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CENTER PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE "XYZ" TO CENTER
           DISPLAY CENTER
           STOP RUN.
