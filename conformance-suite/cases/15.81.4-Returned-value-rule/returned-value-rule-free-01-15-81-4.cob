*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb32_dec_carrier_intrinsic_argument
*> rules: [RV-15.81.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> AN ARITHMETIC-EXPRESSION ARGUMENT IS LEGAL IN EVERY INTRINSIC POSITION, IN EVERY ARITHMETIC MODE.
      *> 15.3 type 10 admits "An arithmetic expression or a numeric data item" and ARITHMETIC IS STANDARD-DECIMAL
      *> is source-level and legal at 2014 and 2023, so every line below is conforming COBOL.
      *>
      *> ⛔ THIS GOLDEN EXISTS BECAUSE NONE OF IT COMPILED (fix-queue PB32/PB14).
      *> NumX carries THREE carriers - the exact scaled Int128, the CobolDec SDIDI, and binary64 - and the
      *> intrinsic renderer's arms were written for two. Under a standard arithmetic mode NumericRenderer's
      *> CombineCore and Power return Dec-carried values, so an arithmetic-expression argument arrived at
      *> MaxScaled(params Int128[]) as a raw CobolDec, which has no conversion operator. The user saw the
      *> generated C# fail on conforming source:
      *>     COMPUTE R = FUNCTION MAX(A + B, B)
      *>     error: backend compilation failed (generated C# at ...g.cs):
      *>       error CS1503: Argument 1: cannot convert from 'WiseOwl.Cobol.Runtime.CobolDec' to 'System.Int128'
      *> That is the PB2 shape on the Dec axis: an INTERNAL failure escaping as a backend error, phrased in C#
      *> the programmer never asked to see.
      *>
      *> ⚠ THE SPREAD IS THE POINT, AND IT IS WHY THE LANDING IS AT Arg() AND NOT IN EACH ARM. Fixing only
      *> NumericRenderer.Align recovered the variadic family that routes through it - MAX, MIN, MOD, MEDIAN -
      *> and left ABS, SIGN, INTEGER, FRACTION-PART and FACTORIAL still failing, because those arms consume
      *> Arg(...).Expr or AsInt directly. All nine are pinned here so a future arm cannot regress a subset.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB32DECARG.
       OPTIONS. ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(9)V99 VALUE 3.5.
       01 B  PIC S9(9)V99 VALUE 7.25.
       01 R  PIC S9(9)V99.
       01 I  PIC S9(9).
       01 J  PIC S9(9) VALUE 3.
       PROCEDURE DIVISION.
      *> The variadic family - reached through AlignedArgs.
           COMPUTE R = FUNCTION MAX(A + B, B)
           DISPLAY "MAX=" R
           COMPUTE R = FUNCTION MIN(A + B, B)
           DISPLAY "MIN=" R
      *> ⚠ MOD's OPERANDS ARE INTEGERS, AND THIS LINE USED SCALED ONES (corrected
      *> with fix-queue PB40). 15.64.3 r1 is "Argument-1 and argument-2 shall be
      *> integers" - MOD is a 15.3 TYPE 6 position, not the type 10 this file's
      *> header cites for the rest of the family - so `FUNCTION MOD(A + B, B)`
      *> over PIC S9(9)V99 items was ILLEGAL SOURCE that this golden asserted
      *> COMPILES. It was accepted only because the argument screen tested CLASS,
      *> and a scaled numeric item is class numeric. The dec-carrier point is
      *> untouched: `J + 10` is still an arithmetic-expression argument reaching
      *> the AlignedArgs route under ARITHMETIC IS STANDARD-DECIMAL.
           COMPUTE R = FUNCTION MOD(J + 10, 7)
           DISPLAY "MOD=" R
           COMPUTE R = FUNCTION MEDIAN(A + B, B, A)
           DISPLAY "MEDIAN=" R
      *> The single-argument arms - reached through Arg().Expr, which Align never sees.
           COMPUTE R = FUNCTION ABS(A - B)
           DISPLAY "ABS=" R
           COMPUTE I = FUNCTION SIGN(A - B)
           DISPLAY "SIGN=" I
           COMPUTE I = FUNCTION INTEGER(A + B)
           DISPLAY "INTEGER=" I
           COMPUTE R = FUNCTION FRACTION-PART(A + B)
           DISPLAY "FRACTION=" R
      *> The integer-argument arm - reached through AsInt, a third route again.
           COMPUTE I = FUNCTION FACTORIAL(A - A + 3)
           DISPLAY "FACTORIAL=" I
           GOBACK.
END PROGRAM PB32DECARG.
*>--- test
*> id: pb9_reserved_intrinsic_names
*> rules: [RV-15.81.4-1, FMT-15.81.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB9 - the FOUR intrinsic function names that are ALSO reserved words, in the KEYWORD-OMITTED form.
      *> 8.4.3.2.3 SR2 lets the word FUNCTION be omitted for any intrinsic the REPOSITORY declares. 8.9 lists
      *> the reserved words and 8.11 the intrinsic function names; their intersection is exactly four -
      *> LENGTH, RANDOM, SIGN, SUM - and three of them were unreachable without the keyword: the parser's
      *> cobolWord funnel excluded them, so `COMPUTE N = SUM(1 2 3)` was COBOL0001. LENGTH already worked and
      *> is the precedent the other three now follow.
      *>
      *> ⛔ ADMITTING THEM IS SAFE FOR THE REASON D2's AMBIGUITY DOES NOT APPLY: a reserved word can never be a
      *> user-defined data name (8.3.2.4.1), so `SUM(x)` cannot be a subscripted data reference. The words stay
      *> funnel-gated, so each is still REJECTED in a definition slot - the negative fixture pins that, because
      *> a fix that opened them up as data names would pass this file and still be wrong.
      *>
      *> Both reference forms are exercised side by side: the keyword-omitted form and the FUNCTION-keyword
      *> form are the SAME reference and must yield the same value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9RESERVEDFN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC X(5) VALUE "ABCDE".
       01 NEG PIC S9(4)V9 VALUE -3.5.
       01 POS PIC S9(4)V99 VALUE 42.25.
       01 ZER PIC S9(4)V9 VALUE 0.
       01 N   PIC S9(4) SIGN IS LEADING SEPARATE.
       01 R   PIC 9V9(4).
       PROCEDURE DIVISION.
      *> LENGTH - 15.50.3: the number of character positions in argument-1. A PIC X(5) is 5.
           COMPUTE N = LENGTH(A)           DISPLAY "LEN-K=" N
           COMPUTE N = FUNCTION LENGTH(A)  DISPLAY "LEN-F=" N

      *> SIGN - 15.81.4 r1: (1) when argument-1 > 0, (0) when zero, (-1) when < 0.
           COMPUTE N = SIGN(NEG)           DISPLAY "SGN-NEG=" N
           COMPUTE N = SIGN(ZER)           DISPLAY "SGN-ZER=" N
           COMPUTE N = SIGN(POS)           DISPLAY "SGN-POS=" N
           COMPUTE N = FUNCTION SIGN(NEG)  DISPLAY "SGN-F=" N

      *> SUM - 15.88.4: the sum of the arguments. 1 + 2 + 3 = 6.
           COMPUTE N = SUM(1 2 3)          DISPLAY "SUM-K=" N
           COMPUTE N = FUNCTION SUM(1 2 3) DISPLAY "SUM-F=" N

      *> RANDOM - 15.75.4: a value in the range 0 <= value < 1, so the assertion is STRUCTURAL (the PB7
      *> convention for a value that is not reproducible), and it is the ZERO-ARGUMENT reference form.
           COMPUTE R = RANDOM
           IF R >= 0 AND R < 1 DISPLAY "RND-K-IN-RANGE"
              ELSE DISPLAY "RND-K-BAD" END-IF
           COMPUTE R = FUNCTION RANDOM
           IF R >= 0 AND R < 1 DISPLAY "RND-F-IN-RANGE"
              ELSE DISPLAY "RND-F-BAD" END-IF

      *> The same words in their RESERVED-KEYWORD roles must be untouched by the name-slot admission:
      *> SIGN IS LEADING SEPARATE is declared on N above and prints with its separate sign below.
           MOVE -7 TO N
           DISPLAY "SIGNCLAUSE=" N
           GOBACK.
END PROGRAM PB9RESERVEDFN.
