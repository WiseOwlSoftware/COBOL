      *>--- conformance-case
      *> id: 2002-RV-15_58-p2
      *> rules: [2002-RV-15.58-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.58 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LETTERS-DATA PIC X(9) VALUE "ABCDEFGHI".
       01  LETTERS REDEFINES LETTERS-DATA.
           05  LTR PIC X OCCURS 9 TIMES.
       01  N   PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY LTR (FUNCTION ORD-MAX (3 9 2)).
           DISPLAY LTR (FUNCTION ORD-MIN (3 9 2)).
           DISPLAY LTR (FUNCTION MOD (11 3)).
           DISPLAY LTR (FUNCTION SIGN (-5) + 2).
           DISPLAY LTR (FUNCTION FACTORIAL (3)).
           DISPLAY LTR (FUNCTION INTEGER (2.7)).
           DISPLAY LETTERS-DATA (FUNCTION ORD-MIN (5 1 7) :
               FUNCTION ORD-MAX (1 2 9 4)).
           COMPUTE N = FUNCTION ORD-MAX (1 2 9 4) * 1000
               + FUNCTION ORD-MIN (5 1 7).
           DISPLAY N.
           STOP RUN.
