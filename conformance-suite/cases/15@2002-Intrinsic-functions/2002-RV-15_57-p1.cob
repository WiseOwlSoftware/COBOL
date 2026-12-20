      *>--- conformance-case
      *> id: 2002-RV-15_57-p1
      *> rules: [2002-RV-15.57-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.57 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 999.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD("A") TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FUNCTION ORD(" ") TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
