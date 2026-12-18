      *>--- conformance-case
      *> id: 2002-GR-8_5_1_2-p1
      *> rules: [2002-GR-8.5.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.2 p1 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  PART-A.
               10  A1      PIC X(2).
               10  A2      PIC X(3).
           05  PART-B      PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCDEFGHI" TO REC.
           DISPLAY REC.
           DISPLAY PART-A.
           DISPLAY A1.
           DISPLAY A2.
           DISPLAY PART-B.
           STOP RUN.
