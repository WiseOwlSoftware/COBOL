      *>--- conformance-case
      *> id: SR-13_18_44_3-5
      *> rules: [SR-13.18.44.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.3 SR5 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM OCCURS 3 TIMES.
               10  FLD-A      PIC X(4).
               10  FLD-B      REDEFINES FLD-A PIC 9(4).
       01  N              PIC 9(4).
       01  N-E PIC ZZZ9.
       01  FLD-B-E1 PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE "0042" TO FLD-A (2)
           MOVE "0007" TO FLD-A (3)
           COMPUTE N = FLD-B (2) + 1
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FLD-B (3) + FLD-B (2)
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FLD-B (2) TO FLD-B-E1
           DISPLAY FLD-B-E1
           STOP RUN.
