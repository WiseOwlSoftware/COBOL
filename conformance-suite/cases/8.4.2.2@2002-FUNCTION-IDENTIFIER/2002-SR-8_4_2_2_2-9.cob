      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-9
      *> rules: [2002-SR-8.4.2.2.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR9 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(5) VALUE "ABCDE".
       01 WS-N   PIC 9.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION MOD(FUNCTION INTEGER(7.9) 3)
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY WS-STR(FUNCTION INTEGER-PART(2.7):1)
           STOP RUN.
