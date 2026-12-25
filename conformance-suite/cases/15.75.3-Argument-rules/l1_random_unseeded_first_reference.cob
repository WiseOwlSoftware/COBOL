      *>--- conformance-case
      *> id: l1_random_unseeded_first_reference
      *> rules: [AR-15.75.3-4, RV-15.6-T21.69, RV-15.75.1-p1,
      *>    2014-AR-15.70.2-4, 2014-AR-15.70.2-5, 2014-RV-15.6-T22.64, 1989-AR-A.2.35.3-4, 2002-AR-15.62.2-5, AR-15.75.3-5,
      *>    1989-AR-A.2.35.3-3, 2002-AR-15.62.2-4, 2002-RV-15.62-p1,
      *>    2014-RV-15.70-p1]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> ISO §2023:15.75.3 AR4 — RANDOM's UNSEEDED FIRST reference in the run
      *> unit: "If the first reference to this function in the run unit
      *> does not specify argument-1, the seed value is defined by the
      *> implementor." The implementor supplies a seed, so the reference
      *> is well defined and it is what starts the CURRENT sequence.
      *>   cite.py --check 15.75.3 "If the first reference to this
      *>   function in the run unit does not specify argument-1, the
      *>   seed value is defined by the implementor."
      *>     -> OK  §2023:15.75.3 AR4  (Argument rules)
      *>
      *> ⛔ WHY A NEW GOLDEN. 2023/pb1_intrinsic_formats seeds its FIRST
      *> reference (COMPUTE A = FUNCTION RANDOM(7)), so r4's antecedent
      *> — "the FIRST reference ... does not specify argument-1" — is
      *> never entered there. 2023/pb9_reserved_intrinsic_names DOES
      *> enter it (COMPUTE R = RANDOM is its first reference), but its
      *> is PIC 9V9(4): an UNSIGNED display receiver stores the ABSOLUTE
      *> value, so a negative return would read back in range and the
      *> RND-K-IN-RANGE leg would still pass. Every receiver here is
      *> PIC S9V9(9), which carries the sign, so the range leg can fail.
      *> A signed DISPLAY receiver keeps the program standard in every
      *> accepted edition; nine fraction digits make two distinct draws
      *> coincide after truncation only by a vanishing chance.
      *> The 2002 text has the same rules: §2002:15.62.2 AR3, AR4 and AR5,
      *> §2002:15.62.3 RV1 and RV2.
      *>
      *> EVERY LINE DERIVED, r4 first:
      *>  R4-FIRST=IN-RANGE  r4 makes the unseeded first reference well
      *>    defined — a seed exists, therefore a sequence exists — and
      *>    §2023:15.75.4 RV1 fixes its codomain: "The returned value is
      *>    greater than or equal to zero and less than one."
      *>      cite.py --check 15.75.4 "The returned value is greater
      *>      than or equal to zero and less than one."
      *>        -> OK  §2023:15.75.4 RV1  (Returned value rules)
      *>  R4-NEXT=IN-RANGE   §2023:15.75.3 AR5: "In each case, subsequent
      *>    references without specifying argument-1 return the next
      *>    number in the current sequence" — the sequence r4's own seed
      *>    started; §2023:15.75.4 RV1 bounds it again.
      *>  R4-SEQ=ADVANCES    r5's "the NEXT number" of a §2023:15.75.1
      *>    "pseudo-random number from a rectangular distribution": two
      *>    successive draws of a continuous rectangular distribution
      *>    coincide only on a measure-zero event. STRUCTURAL, the same
      *>    convention 2023/pb1_intrinsic_formats' SEQ-ADVANCES uses;
      *>    no implementation number is written down anywhere below.
      *>  R3-RESEED=REPRODUCES  §2023:15.75.3 AR3: "If a subsequent reference
      *>    specifies argument-1, a new sequence of pseudo-random
      *>    numbers is started" — so each FUNCTION RANDOM(7) restarts
      *>    seed 7's sequence and returns its FIRST number — and
      *>    §2023:15.75.4 RV2: "For a given seed value on a given
      *>    implementation, the sequence of pseudo-random numbers will
      *>    always be the same" — so the two firsts are equal, whatever
      *>    the numbers are. This is r4's OTHER half: the implicit seed
      *>    must leave ONE current sequence that an explicit seed
      *>    REPLACES, not a second generator an explicit seed misses.
      *>
      *> The seed VALUE is deliberately unobservable and no golden may
      *> pin a number here: docs/CONFORMANCE.md DOC-A.1-144 records the
      *> r4 determination as per-process OS entropy, so a sequence is
      *> reproducible only from an explicit FUNCTION RANDOM(seed).
      *> The 2014 text: §2014:15.6 Table 22, RANDOM | Int1 | Num |
      *> "Random number; optional argument-1 specifies seed value": the
      *> program writes the function with argument-1 and without it, and
      *> a numeric item receives each value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RND01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1 PIC S9V9(9).
       01 V2 PIC S9V9(9).
       01 W1 PIC S9V9(9).
       01 W2 PIC S9V9(9).
       PROCEDURE DIVISION.
       MAIN.
      *> r4 — THE FIRST reference to RANDOM in this run unit, and it
      *> specifies no argument-1.
           COMPUTE V1 = FUNCTION RANDOM
           IF V1 < 0 OR V1 NOT < 1
               DISPLAY "R4-FIRST=OUT-OF-RANGE"
           ELSE
               DISPLAY "R4-FIRST=IN-RANGE"
           END-IF
      *> r5 — the next number of the sequence r4's seed started.
           COMPUTE V2 = FUNCTION RANDOM
           IF V2 < 0 OR V2 NOT < 1
               DISPLAY "R4-NEXT=OUT-OF-RANGE"
           ELSE
               DISPLAY "R4-NEXT=IN-RANGE"
           END-IF
           IF V1 = V2
               DISPLAY "R4-SEQ=STUCK"
           ELSE
               DISPLAY "R4-SEQ=ADVANCES"
           END-IF
      *> r3 + §2023:15.75.4 RV2 — an explicit seed REPLACES the sequence r4
      *> started, and seed 7 reproduces.
           COMPUTE W1 = FUNCTION RANDOM(7)
           COMPUTE W2 = FUNCTION RANDOM(7)
           IF W1 = W2
               DISPLAY "R3-RESEED=REPRODUCES"
           ELSE
               DISPLAY "R3-RESEED=VARIES"
           END-IF
           STOP RUN.
       END PROGRAM L1RND01.
