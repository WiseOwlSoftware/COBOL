      *>--- conformance-case
      *> id: SR-13_18_40_3-32
      *> rules: [SR-13.18.40.3-32]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR32 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * CONSTANT RECORD WITH FORMAT 1 PICTURE CLAUSES ONLY
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CREC CONSTANT RECORD.
          05 C-A PIC X(3) VALUE "ABC".
          05 C-B PIC 9(2) VALUE 42.
       01  C-B-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY C-A
           MOVE C-B TO C-B-E
           DISPLAY C-B-E
           DISPLAY CREC
           STOP RUN.
