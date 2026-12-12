      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2144-multiply-by-function-rounded
      *> rules: [FMT-14.9.26.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> MULTIPLY Format 2's BY operand is a sending operand and takes no rounded-phrase. Before the fix
      *> ROUNDED after a literal was named (COBOL1689) and after a function-identifier a parse error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY A BY FUNCTION ABS(B) ROUNDED GIVING C
           STOP RUN.
      *>--- test
      *> id: l1c19_multiply_standard_decimal
      *> rules: [GR-14.9.26.4-3]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.26.4 GR3 — MULTIPLY under STANDARD-DECIMAL: product =
      *>   expression
      *> "When format 1 or 2 is used and standard-decimal, or
      *>   standard-binary
      *> arithmetic is in effect, the product equals the result of the
      *>   arithmetic
      *> expression (multiplier * multiplicand) where the values for
      *>   multiplier
      *> and multiplicand are as defined in General rules 1 and 2".
      *> OK  §2023:14.9.26.4 GR3  (General rules)
      *> 11.9.5.2 3) STANDARD-DECIMAL selects 8.8.1.5 standard-decimal
      *>   arithmetic
      *> (34-digit decimal intermediate; every product below is exact
      *>   within it).
      *> The STANDARD-BINARY half is declined (docs/CONFORMANCE.md,
      *>   PB198); this
      *> golden pins the STANDARD-DECIMAL half.  OK  §2023:11.9.5.2 GR3
      *> Transfer into the resultant: no ROUNDED = TRUNCATION
      *>   OK  §2023:14.7.4.3 GR2  (General rules)
      *> ROUNDED without MODE: 11.9.6.3 2) "DEFAULT ROUNDED MODE IS
      *> NEAREST-AWAY-FROM-ZERO is implied"; 14.7.4.3 4) nearest, tie
      *>   away
      *> from zero.  OK  §2023:14.7.4.3 GR4  (General rules)
      *> Needs the 2014 OPTIONS paragraph (lowest edition 2014).
      *> Derivation (exact products by decimal arithmetic):
      *>  P1  12345678901234.5678 * 98765432.1234
      *>      = 1219326311537174198512.63526652 -> 4 decimals,
      *>        truncated:
      *>      1219326311537174198512.6352
      *>  P2  same, ROUNDED: 5th decimal is 6 -> .6353
      *>  F1  format 1: 1.1 * 1.25 = 1.375 stored in K (9V99), truncated
      *>    1.37
      *>  F1R same, ROUNDED: 1.375 -> 1.38 (nearest, away from zero on a
      *>    tie)
      *>  NEG format 1: 3.3 * -2.5 = -8.25 exactly
      *>  CAP V9(12) .5 * 9(10) 2 GIVING 9(20) = 1. Under NATIVE this
      *>    statement
      *>      is refused (14.9.26.3 SR4 composite 32 > 31); SR4 applies
      *>        only
      *>      "When native arithmetic is in effect", so here it is legal
      *>        and
      *>      the product is the expression value 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19F.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(14)V9(4) VALUE 12345678901234.5678.
       01 B PIC 9(8)V9(4) VALUE 98765432.1234.
       01 R1 PIC 9(22).9(4).
       01 R2 PIC 9(22).9(4).
       01 K PIC 9V99 VALUE 1.25.
       01 K2 PIC 9V99 VALUE 1.25.
       01 S PIC S9V99 VALUE -2.5.
       01 E PIC -9.99.
       01 C1 PIC V9(12) VALUE .5.
       01 C2 PIC 9(10) VALUE 2.
       01 C3 PIC 9(20).
       PROCEDURE DIVISION.
           MULTIPLY A BY B GIVING R1
           DISPLAY "P1=" R1
           MULTIPLY A BY B GIVING R2 ROUNDED
           DISPLAY "P2=" R2
           MULTIPLY 1.1 BY K
           MOVE K TO E
           DISPLAY "F1=" E
           MULTIPLY 1.1 BY K2 ROUNDED
           MOVE K2 TO E
           DISPLAY "F1R=" E
           MULTIPLY 3.3 BY S
           MOVE S TO E
           DISPLAY "NEG=" E
           MULTIPLY C1 BY C2 GIVING C3
           DISPLAY "CAP=" C3
           GOBACK.
       END PROGRAM L1C19F.
      *>--- test
      *> id: pb1142-multiply-alphanumeric-function
      *> rules: [SR-14.9.26.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1142 - ISO 14.9.26.3 SR1: "Identifier-1 and identifier-2 shall reference a data item
      *> of category numeric." A function-identifier references a temporary whose class and category are
      *> the function's type (15.2), and UPPER-CASE's is alphanumeric, so it is not a MULTIPLY operand
      *> (COBOL0844, the 8.8.1.1 class screen COMPUTE already applied). The operand-wrapper walk bound
      *> the function UNSCREENED and digit-decoded "12": B became 3.3 x 12 = 39.6 under STRICT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1142N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(3)V9 VALUE 3.3.
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY FUNCTION UPPER-CASE("12") BY B.
           DISPLAY B.
           STOP RUN.
      *>--- test
      *> id: l1c19-multiply-giving-alphanumeric
      *> rules: [SR-14.9.26.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.26.3 SR2 — MULTIPLY GIVING into an alphanumeric item
      *>   is refused
      *> "Identifier-3 shall reference a data item of category numeric
      *>   or
      *> numeric-edited."
      *> OK  §2023:14.9.26.3 SR2  (Syntax rules)
      *> Identifier-3 is the GIVING resultant (format 2). R-X is PIC
      *>   X(6),
      *> category alphanumeric, so the source shall be rejected in every
      *>   edition.
      *> Everything else is valid: A and B are numeric, the GIVING into
      *>   R-N
      *> (numeric) and R-E (numeric-edited) are the two admitted
      *>   categories.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 3.
       01 B PIC 9(2) VALUE 4.
       01 R-N PIC 9(4).
       01 R-E PIC ZZZ9.
       01 R-X PIC X(6).
       PROCEDURE DIVISION.
           MULTIPLY A BY B GIVING R-N
           MULTIPLY A BY B GIVING R-E
           MULTIPLY A BY B GIVING R-X
           STOP RUN.
      *>--- test
      *> id: l1c19-multiply-alphanumeric-literal
      *> rules: [SR-14.9.26.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.26.3 SR3 — a MULTIPLY literal operand that is not
      *>   numeric
      *> "Literal-1 and literal-2 shall be numeric literals."
      *> OK  §2023:14.9.26.3 SR3  (Syntax rules)
      *> "12" is an alphanumeric literal (8.3.3.2), not a numeric
      *>   literal, used as
      *> literal-1 of format 1 - the source shall be rejected in every
      *>   edition.
      *> The numeric literal 12 in the same position is valid.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(4) VALUE 4.
       PROCEDURE DIVISION.
           MULTIPLY 12 BY B
           MULTIPLY "12" BY B
           STOP RUN.
      *>--- test
      *> id: l1c19-multiply-alphanumeric-literal-2
      *> rules: [SR-14.9.26.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.26.3 SR3 — a MULTIPLY literal-2 (format 2) that is not
      *>   numeric
      *> "Literal-1 and literal-2 shall be numeric literals."
      *> OK  §2023:14.9.26.3 SR3  (Syntax rules)
      *> Format 2 (GIVING): the BY operand "3" is an alphanumeric
      *>   literal used as
      *> literal-2 - the source shall be rejected in every edition. The
      *>   numeric
      *> literal 3 in the same position is valid.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 4.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           MULTIPLY A BY 3 GIVING R
           MULTIPLY A BY "3" GIVING R
           STOP RUN.
      *>--- test
      *> id: l1c19-multiply-composite-giving-counted
      *> rules: [SR-14.9.26.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.26.3 SR4 — MULTIPLY's native composite counts the
      *>   GIVING operand
      *> "When native arithmetic is in effect, the composite of operands
      *>   described
      *> in 14.7.7, Arithmetic statements, is determined by using all of
      *>   the
      *> operands in the statement."
      *> OK  §2023:14.9.26.3 SR4  (Syntax rules)
      *> 14.7.7 2) a): "the composite of operands shall not contain more
      *>   than 31
      *> digits."  OK  §2023:14.7.7 SR2a  (Arithmetic statements)
      *> 11.9.5.2 4): "If the ARITHMETIC clause is not specified ... it
      *>   is as if
      *> the ARITHMETIC clause were specified with the NATIVE phrase."
      *> OK  §2023:11.9.5.2 GR4  (General rules)
      *> No ARITHMETIC clause, so native arithmetic is in effect.
      *> A is V9(12) (0 integer, 12 decimal digits), B is 9(10).
      *> MULTIPLY A BY B GIVING R19 (R19 is 9(19)): composite = 19
      *>   integer + 12
      *> decimal = 31 digits - valid.
      *> MULTIPLY A BY B GIVING R20 (R20 is 9(20)): composite = 20 + 12
      *>   = 32 > 31
      *> ONLY because the GIVING operand is one of "all of the operands"
      *>   - the
      *> sending operands alone are 10 + 12 = 22. The source shall be
      *>   rejected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE .5.
       01 B PIC 9(10) VALUE 2.
       01 R19 PIC 9(19).
       01 R20 PIC 9(20).
       PROCEDURE DIVISION.
           MULTIPLY A BY B GIVING R19
           MULTIPLY A BY B GIVING R20
           STOP RUN.
