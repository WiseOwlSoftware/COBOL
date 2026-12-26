      *>--- conformance-case
      *> id: function-evaluated-before-its-reference-modifier-85
      *> rules: [1985-GR-IV.4.3.8.4.4-3]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.4.4 GR3c: "If reference modification is
      *> specified in a function reference, the reference modification
      *> is evaluated immediately after evaluation of the function."
      *> §1989:A.2.35.3 AR4: references to RANDOM without argument-1
      *> "return the next number in the current sequence", and
      *> §1989:A.2.35.4 RV2: for a given seed value "the sequence of
      *> pseudo-random numbers will always be the same".
      *> The MOVE evaluates the argument of UPPER-CASE with RANDOM (7),
      *> the first number of seed 7, and then the reference modifier
      *> with the second one; the reference after the MOVE returns the
      *> third. RANDOM (11) starts another sequence before it. The
      *> numbers of seed 7 are then taken one by one: W-NEXT is the
      *> third, and the character is that of the first two.
      *> A compiler that evaluates the modifier first takes its number
      *> from the sequence of 11, and W-NEXT is the second number of 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNREFM85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC X(5) VALUE "abcde".
       01  W-START PIC V9(9).
       01  W-NEXT  PIC V9(9).
       01  W-1     PIC V9(9).
       01  W-2     PIC V9(9).
       01  W-3     PIC V9(9).
       01  P       PIC 9.
       01  R-ITEM  PIC X.
       01  C-ITEM  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE W-START = FUNCTION RANDOM (11).
           MOVE FUNCTION UPPER-CASE
               (X (FUNCTION INTEGER (FUNCTION RANDOM (7) * 3) + 1:3))
               (FUNCTION INTEGER (FUNCTION RANDOM * 3) + 1:1)
               TO R-ITEM.
           COMPUTE W-NEXT = FUNCTION RANDOM.
           COMPUTE W-1 = FUNCTION RANDOM (7).
           COMPUTE W-2 = FUNCTION RANDOM.
           COMPUTE W-3 = FUNCTION RANDOM.
           IF W-NEXT = W-3 AND W-NEXT NOT = W-2
               DISPLAY "THE FUNCTION FIRST"
           ELSE
               DISPLAY "THE MODIFIER FIRST".
           COMPUTE P = FUNCTION INTEGER (W-1 * 3)
               + FUNCTION INTEGER (W-2 * 3) + 1.
           MOVE FUNCTION UPPER-CASE (X (P:1)) TO C-ITEM.
           IF R-ITEM = C-ITEM
               DISPLAY "THE CHARACTER OF BOTH NUMBERS"
           ELSE
               DISPLAY "ANOTHER CHARACTER".
           STOP RUN.
