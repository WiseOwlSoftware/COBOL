      *>--- conformance-case
      *> id: 1989-GR-A_2_32_1-p1
      *> rules: [1989-GR-A.2.32.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MAX) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.32.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.32.1 p1 (THE ORD-MAX FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21OMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION ORD-MAX(3 9 1 9).
           IF NOT (R = 2)
               DISPLAY "BAD OMX1" MOVE 1 TO E.
           COMPUTE R = FUNCTION ORD-MAX("B" "C" "A").
           IF NOT (R = 2)
               DISPLAY "BAD OMX2" MOVE 1 TO E.
           COMPUTE W = FUNCTION MOD(FUNCTION ORD-MAX(3 9 1) 5).
           IF NOT (W = 2)
               DISPLAY "BAD OMX3" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21OMAX OK" ELSE DISPLAY "S21OMAX FAIL".
           STOP RUN.
