      *>--- conformance-case
      *> id: 2002-RV-15_12_3-4
      *> rules: [2002-RV-15.12.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12.3 RV4 (BYTE-LENGTH function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(3) USAGE BIT.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION BYTE-LENGTH(B).
           MOVE N TO N-E
           DISPLAY N-E.
           STOP RUN.
