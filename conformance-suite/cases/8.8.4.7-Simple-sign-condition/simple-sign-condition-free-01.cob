*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: ca8_float_sign_format2
*> rules: [SR-8.8.4.7.3-1, GR-8.8.4.7.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1471 (rewrites CA8). A sign condition on a bare IMPLEMENTOR-DEFINED float name
      *> (FLOAT-SHORT / FLOAT-LONG / FLOAT-EXTENDED) is ISO §2023:8.8.4.7 FORMAT 1, not Format 2:
      *>   §2023:8.8.4.7.3 SR1: "Arithmetic-expression-1 shall be any single numeric data item described
      *>     with a usage other than a standard floating-point usage, or any form of arithmetic
      *>     expression."                                  cite.py: OK  §2023:8.8.4.7.3 SR1
      *>   §2023:8.8.4.7.3 SR2: data-name-1 "described with a standard floating-point usage"
      *>                                                   cite.py: OK  §2023:8.8.4.7.3 SR2
      *>   §2023:3.166 standard binary float = "usages float-binary-32, float-binary-64, and
      *>     float-binary-128"; §2023:3.167 standard decimal float = "usages float-decimal-16 and
      *>     float-decimal-34"                             cite.py: OK  §2023:3.166 / §2023:3.167
      *> so FLOAT-LONG is outside both, and §2023:8.8.4.7.4 GR1's ALGEBRAIC test applies:
      *>   GR1 a) POSITIVE "false if the value is zero or less than zero"
      *>   GR1 b) NEGATIVE "false if it is zero or greater than zero"
      *>   GR1 c) ZERO "true if the value is zero"         cite.py: OK  §2023:8.8.4.7.4 GR1
      *> The earlier CA8 golden expected the Format-2 sign-BIT answer (+0.0 POSITIVE, -0.0
      *> NEGATIVE) on FLOAT-LONG; that pinned the defect. Format 2 itself (FLOAT-BINARY-64) is
      *> pinned at 2014 by conformance:cases/8.8.4.7-Simple-sign-condition/pb1471_sign_condition_float_partition.
      *>
      *> DERIVATION (every value is +0.0, then -0.0, then 3.5 — all exact):
      *>   FL/FS/FX = +0.0 : IS POSITIVE -> NOTPOS (zero), IS ZERO -> ZERO
      *>   FL = -0.0       : IS NEGATIVE -> NOTNEG (zero), IS ZERO -> ZERO
      *>   EVALUATE FL WHEN POSITIVE on -0.0 / +0.0 -> OTHER (zero is not > 0)
      *>   FL = 3.5        : IS POSITIVE -> NORMAL-POS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL USAGE FLOAT-LONG.
       01 FS USAGE FLOAT-SHORT.
       01 FX USAGE FLOAT-EXTENDED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO FL FS FX
           IF FL IS POSITIVE
               DISPLAY "FL-PZERO-POS"
           ELSE
               DISPLAY "FL-PZERO-NOTPOS"
           END-IF
           IF FS IS POSITIVE
               DISPLAY "FS-PZERO-POS"
           ELSE
               DISPLAY "FS-PZERO-NOTPOS"
           END-IF
           IF FX IS POSITIVE
               DISPLAY "FX-PZERO-POS"
           ELSE
               DISPLAY "FX-PZERO-NOTPOS"
           END-IF
           IF (FL) IS POSITIVE
               DISPLAY "PAREN-PZERO-POS"
           ELSE
               DISPLAY "PAREN-PZERO-NOTPOS"
           END-IF
           IF FL IS ZERO
               DISPLAY "FL-PZERO-ZERO"
           ELSE
               DISPLAY "FL-PZERO-NOTZERO"
           END-IF
           EVALUATE FL
               WHEN POSITIVE DISPLAY "EV-PZERO-POS"
               WHEN OTHER    DISPLAY "EV-PZERO-OTHER"
           END-EVALUATE
           COMPUTE FL = FL * -1
           IF FL IS NEGATIVE
               DISPLAY "FL-NZERO-NEG"
           ELSE
               DISPLAY "FL-NZERO-NOTNEG"
           END-IF
           IF FL IS ZERO
               DISPLAY "FL-NZERO-ZERO"
           ELSE
               DISPLAY "FL-NZERO-NOTZERO"
           END-IF
           EVALUATE FL
               WHEN NEGATIVE DISPLAY "EV-NZERO-NEG"
               WHEN OTHER    DISPLAY "EV-NZERO-OTHER"
           END-EVALUATE
           MOVE 3.5 TO FL
           IF FL IS POSITIVE
               DISPLAY "NORMAL-POS"
           END-IF
           GOBACK.
END PROGRAM CA8.
*>--- test
*> id: pb171_sign_condition_operands
*> rules: [SR-8.8.4.7.3-1, GR-8.8.4.7.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB171 - ISO 8.8.4.7.3 SR1 admits "any single numeric data item
      *> described with a usage other than a standard floating-point usage, or any
      *> form of arithmetic expression". These are the shapes that must SURVIVE
      *> the new NonNumericLiteralContext arm, and TWO OF THEM ARE CURRENTLY RIGHT
      *> BY ACCIDENT - which is precisely why they need a golden:
      *>   IF ZERO IS ZERO is TRUE only because the walk's drain returned 0;
      *>   8.8.1.1 names ZERO as the one admissible figurative, so it must stay
      *>   TRUE for the right reason after the fix.
      *> IF A - B IS ... pins the BREADTH-FIRST property (the operand is the WHOLE
      *> expression, SR1) that a depth-first leaf grab would break - the NC250A
      *> IF--TEST-55/56 fact, under its correct clause at last (the code cited
      *> 8.8.4.3, which is the SIMPLE BOOLEAN CONDITION).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB171SIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(4) VALUE 1.
       01 B  PIC S9(4) VALUE 5.
       01 N  PIC S9(4) VALUE -7.
       01 S  PIC S9V9  VALUE 0.5.
       01 FL USAGE FLOAT-SHORT.
       PROCEDURE DIVISION.
       MAIN.
           IF ZERO IS ZERO     DISPLAY "ZZ=T" ELSE DISPLAY "ZZ=F" END-IF
           IF ZERO IS POSITIVE DISPLAY "ZP=T" ELSE DISPLAY "ZP=F" END-IF
           IF ZERO IS NOT POSITIVE
                               DISPLAY "ZNP=T" ELSE DISPLAY "ZNP=F" END-IF
           IF A - B IS POSITIVE
                               DISPLAY "AB-P=T" ELSE DISPLAY "AB-P=F" END-IF
           IF A - B IS NEGATIVE
                               DISPLAY "AB-N=T" ELSE DISPLAY "AB-N=F" END-IF
           IF N IS NEGATIVE    DISPLAY "N=T" ELSE DISPLAY "N=F" END-IF
           IF S IS POSITIVE    DISPLAY "S=T" ELSE DISPLAY "S=F" END-IF
           MOVE -2 TO FL
           IF FL IS NEGATIVE   DISPLAY "FL=T" ELSE DISPLAY "FL=F" END-IF
           IF (FL) IS NEGATIVE DISPLAY "PFL=T" ELSE DISPLAY "PFL=F" END-IF
           GOBACK.
END PROGRAM PB171SIGN.
*>--- test
*> id: pb1471_sign_condition_float_partition
*> rules: [SR-8.8.4.7.3-1, SR-8.8.4.7.3-2, GR-8.8.4.7.4-1, GR-8.8.4.7.4-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1471 — the Format 1 / Format 2 partition of the simple sign condition is keyed
      *> on the STANDARD floating-point usages, not on "any float":
      *>   §2023:8.8.4.7.3 SR1: arithmetic-expression-1 "shall be any single numeric data item
      *>     described with a usage other than a standard floating-point usage, or any form of
      *>     arithmetic expression."                       cite.py: OK  §2023:8.8.4.7.3 SR1
      *>   §2023:8.8.4.7.3 SR2: data-name-1 "described with a standard floating-point usage, and that
      *>     name shall not be enclosed in parentheses."   cite.py: OK  §2023:8.8.4.7.3 SR2
      *>   §2023:3.166 "usages float-binary-32, float-binary-64, and float-binary-128"; §2023:3.167
      *>     "usages float-decimal-16 and float-decimal-34"  cite.py: OK  §2023:3.166 / §2023:3.167
      *>   §2023:8.8.4.7.4 GR2a (Format 2): POSITIVE is "true if the sign of the content of the data
      *>     item identified by data-name-1 is positive"   cite.py: OK  §2023:8.8.4.7.4 GR2
      *>   §2023:8.8.4.7.4 GR1 a)/b) (Format 1): POSITIVE "false if the value is zero or less than
      *>     zero"; NEGATIVE "false if it is zero or greater than zero"  cite.py: OK §2023:8.8.4.7.4 GR1
      *> Directory 2014: FLOAT-BINARY-* (and so Format 2) enter with ISO/IEC 1989:2014.
      *>
      *> DERIVATION — one +0.0 / -0.0 pair per usage:
      *>   FB (FLOAT-BINARY-64, bare)  +0.0 POSITIVE -> T (sign bit clear, GR2 a)
      *>   FB32 (FLOAT-BINARY-32)      +0.0 POSITIVE -> T
      *>   (FB) parenthesized          +0.0 POSITIVE -> F (SR1 NOTE: Format 1, GR1 a)
      *>   FL (FLOAT-LONG, bare)       +0.0 POSITIVE -> F (not standard: Format 1, GR1 a)
      *>   EVALUATE FB WHEN POSITIVE   +0.0          -> POS (GR2 a)
      *>   EVALUATE FL WHEN POSITIVE   +0.0          -> OTHER (GR1 a)
      *>   after * -1 (-0.0):
      *>   FB NEGATIVE -> T (sign bit set, GR2 b);  FB ZERO -> T (GR2 c, sign-agnostic)
      *>   FL NEGATIVE -> F (GR1 b);                FL ZERO -> T (GR1 c)
      *> The NOTE's non-finite edges — GR2 answers "regardless of whether the content of that
      *> item would evaluate to true in a NUMERIC class test or a ZERO sign test" (cite.py: OK
      *> §2023:8.8.4.7.4 GR2); SET CONTENT (§2023:14.9.39.4 GR33/34: "otherwise the sign is positive",
      *> cite.py: OK §2023:14.9.39.4 GR33) builds them:
      *>   -Inf : POSITIVE F, NEGATIVE T, ZERO F
      *>   +NaN : POSITIVE T, NEGATIVE F, ZERO F  (sign bit clear; a NaN is no zero)
      *>   -NaN : POSITIVE F, NEGATIVE T
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1471P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB   USAGE FLOAT-BINARY-64.
       01 FB32 USAGE FLOAT-BINARY-32.
       01 FL   USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO FB FB32 FL.
           IF FB IS POSITIVE DISPLAY "FB-P0-POS T" ELSE DISPLAY "FB-P0-POS F".
           IF FB32 IS POSITIVE DISPLAY "FB32-P0-POS T"
               ELSE DISPLAY "FB32-P0-POS F".
           IF (FB) IS POSITIVE DISPLAY "PAREN-P0-POS T"
               ELSE DISPLAY "PAREN-P0-POS F".
           IF FL IS POSITIVE DISPLAY "FL-P0-POS T" ELSE DISPLAY "FL-P0-POS F".
           EVALUATE FB
               WHEN POSITIVE DISPLAY "EV-FB-P0 POS"
               WHEN OTHER    DISPLAY "EV-FB-P0 OTHER"
           END-EVALUATE.
           EVALUATE FL
               WHEN POSITIVE DISPLAY "EV-FL-P0 POS"
               WHEN OTHER    DISPLAY "EV-FL-P0 OTHER"
           END-EVALUATE.
           COMPUTE FB = FB * -1.
           COMPUTE FL = FL * -1.
           IF FB IS NEGATIVE DISPLAY "FB-N0-NEG T" ELSE DISPLAY "FB-N0-NEG F".
           IF FB IS ZERO DISPLAY "FB-N0-ZERO T" ELSE DISPLAY "FB-N0-ZERO F".
           IF FL IS NEGATIVE DISPLAY "FL-N0-NEG T" ELSE DISPLAY "FL-N0-NEG F".
           IF FL IS ZERO DISPLAY "FL-N0-ZERO T" ELSE DISPLAY "FL-N0-ZERO F".
           SET CONTENT OF FB TO FLOAT-INFINITY SIGN NEGATIVE.
           IF FB IS POSITIVE DISPLAY "NINF-POS T" ELSE DISPLAY "NINF-POS F".
           IF FB IS NEGATIVE DISPLAY "NINF-NEG T" ELSE DISPLAY "NINF-NEG F".
           IF FB IS ZERO DISPLAY "NINF-ZERO T" ELSE DISPLAY "NINF-ZERO F".
           SET CONTENT OF FB TO FLOAT-NOT-A-NUMBER.
           IF FB IS POSITIVE DISPLAY "PNAN-POS T" ELSE DISPLAY "PNAN-POS F".
           IF FB IS NEGATIVE DISPLAY "PNAN-NEG T" ELSE DISPLAY "PNAN-NEG F".
           IF FB IS ZERO DISPLAY "PNAN-ZERO T" ELSE DISPLAY "PNAN-ZERO F".
           SET CONTENT OF FB TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE.
           IF FB IS POSITIVE DISPLAY "NNAN-POS T" ELSE DISPLAY "NNAN-POS F".
           IF FB IS NEGATIVE DISPLAY "NNAN-NEG T" ELSE DISPLAY "NNAN-NEG F".
           GOBACK.
END PROGRAM PB1471P.
*>--- test
*> id: l1c32_sign_condition_format2
*> rules: [SR-8.8.4.7.3-2, GR-8.8.4.7.4-2, FMT-8.8.4.7.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:8.8.4.7.2 Format 2 — the standard-float sign condition: IS, NOT, 3 keywords
      *>
      *> THE FORMAT. §2023:8.8.4.7.2 Format 2 (standard-float):
      *>   data-name-1 IS [ NOT ] { POSITIVE | NEGATIVE | ZERO }
      *> §2023:8.8.4.7.3 SR2: "Data-name-1 shall be the name of a single data item in the data
      *> division described with a standard floating-point usage, and that name shall not
      *> be enclosed in parentheses."
      *> §2023:8.8.4.7.4 GR2: a) POSITIVE true "if the sign of the content ... is positive";
      *> b) NEGATIVE true "if the sign of the content ... is negative"; c) ZERO true "if the
      *> content ... is a valid representation of the numeric value zero".
      *>   cite.py: OK  §2023:8.8.4.7.2   (General format)  [data-name-1 IS [NOT ] ...]
      *>   cite.py: OK  §2023:8.8.4.7.3 SR2  (Syntax rules)
      *>   cite.py: OK  §2023:8.8.4.7.4 GR2  (General rules)  [a), b), c) of GR2]
      *> NOT: §2023:8.8.4.10.1 "A condition is negated by use of the logical operator 'NOT',
      *> which reverses the truth value of the condition to which it is applied."
      *>   cite.py: OK  §2023:8.8.4.10.1   (General)
      *> Directory 2014: FLOAT-BINARY-64 (a §3 standard floating-point usage) enters with
      *> ISO/IEC 1989:2014; Annex E records no 2014->2023 change to the sign condition.
      *> Only non-zero values are used, so no line depends on how a zero is signed (the
      *> Format 1 / Format 2 partition for +0/-0 is SR1/SR2's row, not this one).
      *>
      *> DERIVATION (FB = -2.5, then FB = 3.0; both exactly representable):
      *>   G-1 FB NEGATIVE          sign negative        -> T   (IS, NOT omitted)
      *>   G-2 FB IS POSITIVE       sign not positive    -> F
      *>   G-3 FB IS NOT ZERO       not a zero           -> T
      *>   G-4 FB NOT NEGATIVE      negative, negated    -> F
      *>   MOVE 3.0 TO FB
      *>   G-5 FB IS POSITIVE                            -> T
      *>   G-6 FB ZERO                                   -> F
      *>   G-7 FB IS NOT NEGATIVE                        -> T
      *>   G-8 FB NOT POSITIVE                           -> F
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C32F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB           USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -2.5 TO FB.
           IF FB NEGATIVE DISPLAY "G-1 T" ELSE DISPLAY "G-1 F".
           IF FB IS POSITIVE DISPLAY "G-2 T" ELSE DISPLAY "G-2 F".
           IF FB IS NOT ZERO DISPLAY "G-3 T" ELSE DISPLAY "G-3 F".
           IF FB NOT NEGATIVE DISPLAY "G-4 T" ELSE DISPLAY "G-4 F".
           MOVE 3.0 TO FB.
           IF FB IS POSITIVE DISPLAY "G-5 T" ELSE DISPLAY "G-5 F".
           IF FB ZERO DISPLAY "G-6 T" ELSE DISPLAY "G-6 F".
           IF FB IS NOT NEGATIVE DISPLAY "G-7 T" ELSE DISPLAY "G-7 F".
           IF FB NOT POSITIVE DISPLAY "G-8 T" ELSE DISPLAY "G-8 F".
           GOBACK.
END PROGRAM L1C32F.
