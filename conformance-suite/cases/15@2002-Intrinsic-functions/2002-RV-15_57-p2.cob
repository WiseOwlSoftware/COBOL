      *>--- conformance-case
      *> id: 2002-RV-15_57-p2
      *> rules: [2002-RV-15.57-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.57 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.57 p1-p2: ORD returns an integer, the ordinal position of
      *> argument-1 in the program collating sequence; the test never
      *> calls ORD and DISPLAYs unedited N; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCDE".
       01 E PIC -(5)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY S(FUNCTION ORD("C") - 64:1)
           COMPUTE E = FUNCTION ORD("A")
           DISPLAY E
           STOP RUN.
