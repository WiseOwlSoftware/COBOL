      *>--- conformance-case
      *> id: SR-13_18_49_3-5
      *> rules: [SR-13.18.49.3-5, 2014-SR-13.18.49.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR5 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  ELEM        PIC X(2) OCCURS 3 TIMES.
       01  REC-B           SAME AS REC-A.
       01  REC-B-E PIC X(6).
       PROCEDURE DIVISION.
           MOVE "AABBCC" TO REC-B
           MOVE "XXYYZZ" TO REC-A
           MOVE REC-B TO REC-B-E
           DISPLAY REC-B-E
           DISPLAY ELEM OF REC-B (2)
           DISPLAY ELEM OF REC-A (3)
           STOP RUN.
