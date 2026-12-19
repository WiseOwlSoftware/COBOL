      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_52
      *> rules: [2002-RV-15.5-T22.52]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 52 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS MYSEQ.
       SPECIAL-NAMES.
           ALPHABET MYSEQ IS "Z" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9.
       01 N2 PIC 9.
       01  N1-E PIC X.
       01  N2-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE N1 = FUNCTION ORD("Z")
           COMPUTE N2 = FUNCTION ORD("A")
           MOVE N1 TO N1-E
           DISPLAY N1-E
           MOVE N2 TO N2-E
           DISPLAY N2-E
           STOP RUN.
