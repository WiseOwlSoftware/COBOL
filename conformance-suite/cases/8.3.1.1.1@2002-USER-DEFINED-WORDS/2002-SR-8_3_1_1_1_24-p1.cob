      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1_24-p1
      *> rules: [2002-SR-8.3.1.1.1.24-p1, 2014-SR-8.3.1.1.1.24-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.24 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
           05 A-1 PIC X(3).
           05 A-2 PIC X(3).
       01 REC-B PIC X(6).
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO REC-A
           MOVE REC-A TO REC-B
           DISPLAY REC-B
           DISPLAY A-2
           STOP RUN.
