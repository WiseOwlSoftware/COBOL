      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_l1_tan_format
      *> rules: [1989-AR-A.2.43.3-1]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_tan_format, whose rows
      *>   are the later editions' successors of the 1985 rows
      *>   named in `rules`.
      *>   §1989:A.2.43.3 AR1 "Argument-1 must be class numeric."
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
       PROGRAM-ID. L1TANFMT85.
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
       END PROGRAM L1TANFMT85.
      *>--- test
      *> id: 1989-RV-A_2_43_1-p1
      *> rules: [1989-RV-A.2.43.1-p1, 1989-FMT-A.2.43.2]
      *> accept: [85]
      *>---
      *> Also the accepted witness of §1989:A.2.43.2, the general format
      *> FUNCTION TAN ( argument-1 ): each reference below writes that
      *> form (kb/Work PB5740).
      *> §1989:A.2.43.1 p1 (THE TAN FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21TAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION TAN(0).
           IF NOT (R = 0)
               DISPLAY "BAD TAN1" MOVE 1 TO E.
           COMPUTE R ROUNDED = FUNCTION TAN(0.7853981634).
           IF NOT (R = 1)
               DISPLAY "BAD TAN2" MOVE 1 TO E.
           COMPUTE R = FUNCTION TAN(0.5).
           IF NOT (R >= 0.546302 AND R < 0.546303)
               DISPLAY "BAD TAN3" MOVE 1 TO E.
           COMPUTE W = FUNCTION TAN(0) + 0.
           IF E = 0 DISPLAY "S21TAN OK" ELSE DISPLAY "S21TAN FAIL".
           EXIT PROGRAM.
       END PROGRAM S21TAN.
