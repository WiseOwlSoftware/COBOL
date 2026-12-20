      *>--- conformance-case
      *> id: 2002-RV-15_18-p2
      *> rules: [2002-RV-15.18-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9(8).
       01  D1-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE D1 = FUNCTION MOD(
               FUNCTION DATE-OF-INTEGER(1), 100000)
           MOVE D1 TO D1-E
           DISPLAY D1-E
           STOP RUN.
