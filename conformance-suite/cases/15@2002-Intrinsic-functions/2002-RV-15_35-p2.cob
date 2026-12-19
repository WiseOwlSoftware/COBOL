      *>--- conformance-case
      *> id: 2002-RV-15_35-p2
      *> rules: [2002-RV-15.35-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.35 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1535.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(8).
       01 N PIC 9(8).
       01  D-E PIC ZZZZZZZ9.
       01  N-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DATE-OF-INTEGER
                (FUNCTION INTEGER-OF-DATE (20000229)) TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE FUNCTION MOD
                (FUNCTION INTEGER-OF-DATE (16010108) 7) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
