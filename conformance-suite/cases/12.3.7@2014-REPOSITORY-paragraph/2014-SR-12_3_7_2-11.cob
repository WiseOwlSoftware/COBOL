      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-11
      *> rules: [2014-SR-12.3.7.2-11]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR11 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PFQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PFQ AS "NOWHERE-EXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9.
       01 R PIC 99.
       PROCEDURE DIVISION USING N RETURNING R.
           IF N = 0 MOVE 0 TO R
           ELSE COMPUTE R = N + FUNCTION PFQ(N - 1).
       END FUNCTION PFQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PFQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           IF FUNCTION PFQ(3) = 6
           DISPLAY "SIX" ELSE DISPLAY "BAD" END-IF
           STOP RUN.
       END PROGRAM PMAIN2.
