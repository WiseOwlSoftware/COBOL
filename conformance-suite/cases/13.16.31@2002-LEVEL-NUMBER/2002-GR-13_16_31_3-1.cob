      *>--- conformance-case
      *> id: 2002-GR-13_16_31_3-1
      *> rules: [2002-GR-13.16.31.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.3 GR1 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       1  REC.
           05 FLD-A PIC X(3) VALUE "ABC".
           05 FLD-B PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
           DISPLAY REC
           DISPLAY FLD-A
           DISPLAY FLD-B
           STOP RUN.
