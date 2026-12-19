      *>--- conformance-case
      *> id: 2002-GR-A_1_1_2-p2
      *> rules: [2002-GR-A.1.1.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.1.2 p2 (Communication section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECDESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  PART-A.
               10  A1      PIC X(3) VALUE "ABC".
               10  FILLER  PIC X    VALUE "-".
           05  PART-B      PIC 9(2) VALUE 42.
       01  PART-B-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY REC
           DISPLAY PART-A
           DISPLAY A1
           MOVE PART-B TO PART-B-E
           DISPLAY PART-B-E
           STOP RUN.
