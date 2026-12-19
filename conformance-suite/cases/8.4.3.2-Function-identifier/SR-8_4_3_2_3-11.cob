      *>--- conformance-case
      *> id: SR-8_4_3_2_3-11
      *> rules: [SR-8.4.3.2.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR11 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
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
           MOVE FUNCTION MOD(FUNCTION INTEGER(7.5), 3) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY WS-STR(FUNCTION INTEGER(2.9):2)
           STOP RUN.
