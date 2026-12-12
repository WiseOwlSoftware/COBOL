      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1-tan-class-numeric
      *> rules: [AR-15.89.3-1]
      *> portable: unverified
      *>---
      *> ISO 15.89.3 r1: "Argument-1 shall be of class numeric."
      *> NOTHING in the corpus screened TAN. pb1-numeric-arg-trig-
      *> family covers ACOS, ASIN and ATAN only (its own comment says
      *> so; its NAME does not) and pb52-intrinsic-argument-stage
      *> covers SQRT only, so a reader scanning for "is the trig
      *> family screened?" would have read TAN as covered while no
      *> spec-derived test named it at all.
      *>
      *> TWO OPERANDS, ONE RULE, BOTH DECIDABLE AT BIND TIME.
      *> (1) PIC X(3) is class ALPHANUMERIC (ISO 8.5.2.1 Table 2).
      *> (2) PIC ZZ9.99 is category NUMERIC-EDITED, which Table 2 puts
      *> under class ALPHANUMERIC when its usage is display - the
      *> rule says CLASS, so however numeric the item looks it is not
      *> a legal argument-1. A screen written on CATEGORY rather than
      *> CLASS passes the first line and fails only on the second.
      *>
      *> Edition-invariant: TAN is a COBOL-85 Intrinsic Function
      *> Module member and 15.89.3 r1 has no edition-conditional
      *> wording, so the rejection is owed at every edition. (This is
      *> why the reject-at header carries 85, where pb1's does not:
      *> ACOS/ASIN/ATAN are post-85 and fall at 85 to the edition
      *> gate instead of to the class screen.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TANCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 E PIC ZZ9.99.
       01 R PIC S9(6)V99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TAN(A).
           COMPUTE R = FUNCTION TAN(E).
           STOP RUN.
      *>--- test
      *> id: l1_tan_format
      *> rules: [AR-15.89.3-1, FMT-15.89.2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO §2023:15.89.2 general format — FUNCTION TAN ( argument-1 )
      *> "<u>FUNCTION</u> <u>TAN</u> ( argument-1 )": both words
      *> underlined (required), exactly one argument inside required
      *> parentheses, nothing bracketed - so unlike 15.75.2 RANDOM
      *> there is NO no-argument form, and unlike the repeating
      *> families there is no "{ argument } ..." to admit a table(ALL)
      *> subscript. No conformance golden or negative fixture named
      *> TAN before this one; the only corpus occurrences were
      *> nist/programs/IF139A.cob, a regression net that cannot close
      *> a row.
      *>
      *> THE FORMAT IS EXERCISED OVER EVERY SHAPE argument-1 ADMITS.
      *> ISO 15.3 type 10: "An arithmetic expression or a numeric data
      *> item shall be specified" - LIT is a numeric literal, ITEM a
      *> numeric data item, EXPR an arithmetic expression and NEST a
      *> nested function-identifier. A format silently narrowed to a
      *> bare identifier passes LIT and ITEM and fails EXPR and NEST,
      *> which is why all four are written.
      *> The complement - a SECOND argument, which the format has no
      *> place for - is the negative fixture l1-tan-two-arguments.
      *>
      *> VALUES, from ISO 15.89.4 r1 ("The returned value is the
      *> approximation of the tangent of argument-1"): tan(0) = 0
      *> exactly, and at the eighth-turn tan is +1 / -1. The
      *> eighth-turn argument is written as the 17-digit decimal value
      *> of pi/4 and the receiver ROUNDS at 6 fraction digits (ISO
      *> 14.7.4), so the expected digits are the exact mathematical
      *> values and any approximation accurate to better than 5e-7
      *> produces them - the accuracy itself is implementor-defined
      *> under native arithmetic (15.4.1), and native arithmetic is in
      *> effect because no ARITHMETIC clause is written (8.8.1.3).
      *> The non-zero pins are what stop a stub returning 0 for every
      *> argument from passing the four zero lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TANFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-B PIC S9(3)V9(9) SIGN LEADING SEPARATE.
       01 T-6 PIC S9V9(6) SIGN LEADING SEPARATE.
       01 W-Z PIC S9V9(9) VALUE 0.
       01 W-Q PIC S9V9(16) VALUE 0.7853981633974483.
       01  T-6-E PIC +9.999999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE T-B = FUNCTION TAN(0)
           IF T-B = 0
               DISPLAY "LIT=ZERO"
           ELSE
               DISPLAY "LIT=NONZERO"
           END-IF
           COMPUTE T-B = FUNCTION TAN(W-Z)
           IF T-B = 0
               DISPLAY "ITEM=ZERO"
           ELSE
               DISPLAY "ITEM=NONZERO"
           END-IF
           COMPUTE T-B = FUNCTION TAN(W-Z + 0)
           IF T-B = 0
               DISPLAY "EXPR=ZERO"
           ELSE
               DISPLAY "EXPR=NONZERO"
           END-IF
           COMPUTE T-B = FUNCTION TAN(FUNCTION TAN(0))
           IF T-B = 0
               DISPLAY "NEST=ZERO"
           ELSE
               DISPLAY "NEST=NONZERO"
           END-IF
           COMPUTE T-6 ROUNDED = FUNCTION TAN(W-Q)
           MOVE T-6 TO T-6-E
           DISPLAY "EIGHTH=" T-6-E
           COMPUTE T-6 ROUNDED = FUNCTION TAN(0 - W-Q)
           MOVE T-6 TO T-6-E
           DISPLAY "NEIGHTH=" T-6-E
           EXIT PROGRAM.
       END PROGRAM L1TANFMT.
