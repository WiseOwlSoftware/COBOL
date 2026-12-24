      *>--- conformance-case
      *> id: pb5886_integer_term_shapes
      *> rules: [AR-15.3-6, RV-15.64.1-p2, RV-15.70.1-p2,
      *>    2014-FMT-15.59.1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5886 - the complement of the fail-closed type 6
      *> screen: integer terms, and sums, differences and products
      *> of them, stay integer arguments.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified"; §1989:A.2.2
      *> AR4 (cite.py --check): "An arithmetic expression which
      *> will always result in an integer value must be specified".
      *> The screen fails closed and decides exactly (kb/Work
      *> PB5886, PB5891): the argument's value is a polynomial in
      *> its terms (a quotient by a nonzero literal is the product
      *> by its reciprocal; a function is a term, of the type its
      *> definition gives for its arguments), and it is admitted
      *> only when every intermediate is exact and the polynomial is
      *> an integer for every value of its terms.
      *> An integer function is an integer term by its type, so
      *> with A = "B" (ordinal 67 in the native collating sequence,
      *> as ORD ("A") is 66) and N = 1, MOD (x, 1000) is x for each
      *> argument below (§2023:15.64.4 RV1):
      *>   FUNCTION ORD (A)                       = 67
      *>   FUNCTION ORD (A) * 2 + 1               = 135
      *>   FUNCTION ORD (A) - FUNCTION INTEGER (N) = 66
      *>   FUNCTION ORD (A) * FUNCTION MOD (N 3)  = 67
      *>   FUNCTION ORD (A) * 0.5 * 2             = 67
      *>   7 / 7 + N (a literal quotient of 1)    = 2
      *>   N ** 2 + FUNCTION ORD (A)              = 68
      *>   - FUNCTION ORD (A) + 100               = 33
      *> A function whose type depends on its arguments' types takes
      *> an argument's type from the same reading (kb/Work PB5886
      *> review round 2, R2-1): MAX of integer arguments is an
      *> integer function (§2023:15.59.1), and WN / 2 * 2 and S * 10
      *> are integer arguments. With WN = 3 and S = 1.5:
      *>   FUNCTION MAX (WN / 2 * 2)              = 3
      *>   FACTORIAL (FUNCTION MAX (S * 10) - 12) = 3! = 6
      *>   FUNCTION MAX (FUNCTION MIN (WN / 2 * 2), 1) = 3
      *> A screen that refused a function term for its shape, or a
      *> literal quotient that is an integer, fails here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5886K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X VALUE "B".
       01  N  PIC 9 VALUE 1.
       01  WN PIC 9 VALUE 3.
       01  S  PIC 9V9 VALUE 1.5.
       01  R  PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) * 2 + 1, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A)
               - FUNCTION INTEGER (N), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A)
               * FUNCTION MOD (N 3), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) * 0.5 * 2, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (7 / 7 + N, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (N ** 2 + FUNCTION ORD (A), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (- FUNCTION ORD (A) + 100, 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION MAX (WN / 2 * 2), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION MAX (S * 10) - 12).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION MOD (FUNCTION MAX
               (FUNCTION MIN (WN / 2 * 2), 1), 1000).
           MOVE R TO R-E
           DISPLAY R-E.
           STOP RUN.
