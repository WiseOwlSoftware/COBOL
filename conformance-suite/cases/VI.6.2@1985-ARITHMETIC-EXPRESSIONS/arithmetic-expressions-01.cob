      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_2_2-T1_1
      *> rules: [1985-GR-VI.6.2.2-T1.1, 1985-GR-VI.6.2.2-T1.2, 1985-GR-VI.6.2.2-T1.3, 1985-GR-VI.6.2.2-T1.4, 1985-GR-VI.6.2.2-T1.5, 1985-GR-VI.6.2.2-T2.1, 1985-GR-VI.6.2.2-T2.2, 1985-SR-VI.6.2.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.2.2 Table 1 row 1; §1985:VI.6.2.2 Table 1 row 2;
      *> §1985:VI.6.2.2 Table 1 row 3; §1985:VI.6.2.2 Table 1 row 4;
      *> §1985:VI.6.2.2 Table 1 row 5; §1985:VI.6.2.2 Table 2 row 1;
      *> §1985:VI.6.2.2 Table 2 row 2; §1985:VI.6.2.1 p1 (ARITHMETIC
      *> EXPRESSIONS). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: every binary operator + - * / ** and both unary
      * operators of VI.6.2.2, the figurative constant ZERO as an
      * operand (VI.6.2.1), parentheses. A = 7, B = 2. Expect:
      * +0009.00 +0005.00 +0014.00 +0003.50 +0049.00 +0007.00
      * -0007.00 +0007.00 +0045.00 +0009.00 +0004.00
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09ARI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC S9(4) VALUE 7.
       77  B PIC S9(4) VALUE 2.
       77  R PIC S9(4)V99.
       77  D PIC +9(4).99.
       PROCEDURE DIVISION.
       P0.
           COMPUTE R = A + B.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = A - B.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = A * B.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = A / B.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = A ** B.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = + A.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = - A.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = ZERO + A.
           MOVE R TO D. DISPLAY D.
           COMPUTE R = ( A + B ) * ( A - B ).
           MOVE R TO D. DISPLAY D.
           COMPUTE R = A - ( - B ).
           MOVE R TO D. DISPLAY D.
           COMPUTE R = - B ** 2.
           MOVE R TO D. DISPLAY D.
           EXIT PROGRAM.
       END PROGRAM S09ARI.
      *>--- test
      *> id: g85_bf14_01
      *> rules: [1985-GR-VI.6.2.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.2.3 GR1 - parentheses first, innermost set first;
      *> otherwise unary +/-, then **, then * and /, then + and -.
      *> L1 (14 not 20) fails if + binds before *; L2 (20) if parentheses
      *> are ignored; L3 (18 not 36) and L5 (38 not 100) if ** does not
      *> bind before * and +; L4 (+4 not -4) and L9 (+25 not -25) if unary
      *> minus does not bind before **; L6, L7 if nested parentheses are not
      *> evaluated least inclusive first; L8 if same-level parenthesized
      *> sets are not each evaluated before the operators between them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1401.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 C PIC 9 VALUE 4.
       01 R PIC S999 VALUE 0.
       01 E PIC -999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = A + B * C.
           MOVE R TO E.
           DISPLAY "L1 " E.
           COMPUTE R = (A + B) * C.
           MOVE R TO E.
           DISPLAY "L2 " E.
           COMPUTE R = A * B ** 2.
           MOVE R TO E.
           DISPLAY "L3 " E.
           COMPUTE R = - A ** 2.
           MOVE R TO E.
           DISPLAY "L4 " E.
           COMPUTE R = A + B ** 2 * C.
           MOVE R TO E.
           DISPLAY "L5 " E.
           COMPUTE R = ((A + B) * (C - A)) - B.
           MOVE R TO E.
           DISPLAY "L6 " E.
           COMPUTE R = (A + (B * (C + 1))) * 2.
           MOVE R TO E.
           DISPLAY "L7 " E.
           COMPUTE R = A * (B + C) - B * C.
           MOVE R TO E.
           DISPLAY "L8 " E.
           COMPUTE R = - (A + B) ** 2.
           MOVE R TO E.
           DISPLAY "L9 " E.
           EXIT PROGRAM.
       END PROGRAM G85BF1401.
      *>--- test
      *> id: 1985-GR-VI_6_2_3-5
      *> rules: [1985-GR-VI.6.2.3-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.2.3 GR5 (ARITHMETIC EXPRESSIONS). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A    PIC 9 VALUE 4.
       01  Z    PIC 9 VALUE 0.
       01  R    PIC -9.
       01  S    PIC 9 VALUE 7.
       01  S-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = A ** 0.5
           DISPLAY R
           COMPUTE S = Z ** 0
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE
           MOVE S TO S-E
           DISPLAY S-E
           EXIT PROGRAM.
       END PROGRAM EXPTST.
      *>--- test
      *> id: pb5186_negative_base_real_root_85
      *> rules: [1985-GR-VI.6.2.3-5]
      *> accept: [85]
      *>---
      *> kb/Work PB5186. X3.23-1985 VI-6.2.3 GR5c: "If no real number
      *> exists as the result of the evaluation, the size error
      *> condition exists" - so a negative base raised to p/q, in
      *> lowest terms with q odd, is the real number -|b|**(p/q) for
      *> p odd and |b|**(p/q) for p even, and only an even q (no real
      *> root) is the size error. COBOL-2002 replaced the rule with
      *> the integer-exponent rule (its witness is
      *> pb5186_negative_base_integer_exponent_2002).
      *>   (-32) ** 0.2  = (-32) ** (1/5) = -2
      *>   (-32) ** 0.4  = (-32) ** (2/5) =  4
      *>   (-32) ** -0.2 = 1 / (-2)       = -0.5
      *>   (-4)  ** 0.5  : no real result, SIZE ERROR, R unchanged
      *>   ((-32) ** 0.2) * 3              = -6
      *>   (-32) ** 1.0  = -32 (an integer exponent written 1.0)
      *>   MAX (-32 -40) ** 0.6 = (-32) ** (3/5) = -8 (the exact arm)
      *>   IF (-32) ** 0.2 < 0 is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5186RR85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NB   PIC S99 VALUE -32.
       01  N40  PIC S99 VALUE -40.
       01  N4   PIC S9 VALUE -4.
       01  EX   PIC S9V9 VALUE 0.4.
       01  EN   PIC S9V9 VALUE -0.2.
       01  R    PIC S99V99 VALUE 77.
       01  RE   PIC -99.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = NB ** 0.2
               ON SIZE ERROR DISPLAY "SIZE ERROR 1"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = NB ** EX
               ON SIZE ERROR DISPLAY "SIZE ERROR 2"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = NB ** EN
               ON SIZE ERROR DISPLAY "SIZE ERROR 3"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           MOVE 77 TO R.
           COMPUTE R ROUNDED = N4 ** 0.5
               ON SIZE ERROR DISPLAY "SIZE ERROR 4"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = (NB ** 0.2) * 3
               ON SIZE ERROR DISPLAY "SIZE ERROR 5"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = NB ** 1.0
               ON SIZE ERROR DISPLAY "SIZE ERROR 6"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = FUNCTION MAX (NB N40) ** 0.6
               ON SIZE ERROR DISPLAY "SIZE ERROR 7"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           IF NB ** 0.2 < 0 DISPLAY "NEGATIVE".
           EXIT PROGRAM.
       END PROGRAM PB5186RR85.
      *>--- test
      *> id: 1985-GR-VI_6_2_3-6
      *> rules: [1985-GR-VI.6.2.3-6]
      *> accept: [85]
      *>---
      *> §1985:VI.6.2.3 GR6 (ARITHMETIC EXPRESSIONS). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ARITHEX.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  BIG-INT   PIC 9(18)  VALUE 1.
000700 01  BIG-FRAC  PIC V9(18) VALUE 0.5.
000800 01  RESULT-ED PIC 9.9.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     COMPUTE RESULT-ED = BIG-INT + BIG-FRAC.
001200     DISPLAY RESULT-ED.
001300     EXIT PROGRAM.
       END PROGRAM ARITHEX.
      *>--- test
      *> id: pb5924-arith-alnum-operand-85
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.2.1 (cite.py: OK): "must represent
      *> either numeric elementary items or numeric literals"
      *> An alphanumeric item as an operand of the arithmetic expression
      *> in a relation condition: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AX PIC X(3) VALUE "001".
       PROCEDURE DIVISION.
       P0.
           IF AX + 1 = 2 DISPLAY "Y".
           STOP RUN.
      *>--- test
      *> id: pb5924-arith-edited-operand-85
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.2.1 (cite.py: OK): "must represent
      *> either numeric elementary items or numeric literals"
      *> A numeric-edited item is not a numeric elementary item: as a
      *> COMPUTE operand it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       01  ED PIC ZZ9 VALUE "  7".
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = ED + 1.
           STOP RUN.
      *>--- test
      *> id: pb5924-arith-group-operand-85
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.2.1 (cite.py: OK): "must represent
      *> either numeric elementary items or numeric literals"
      *> A group item is not a numeric elementary item, even when its
      *> only subordinate is numeric: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       01  G.
           05  GE PIC 9(3) VALUE 4.
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = G + 1.
           STOP RUN.
      *>--- test
      *> id: pb5924-arith-numeric-operands-85
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.6.2.1 (cite.py: OK): "must represent
      *> either numeric elementary items or numeric literals"
      *> Numeric elementary items of usage display and computational,
      *> numeric literals and ZERO: compile, and evaluate algebraically.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       01  C  PIC S9(3) COMP VALUE -2.
       01  R  PIC 9(3).
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
       P0.
           COMPUTE R = N * 2 + C - ZERO.
           MOVE R TO R-E
           DISPLAY R-E.
           IF N + C = 3 DISPLAY "T2 Y" ELSE DISPLAY "T2 N".
           IF N - 1 > C * 2 DISPLAY "T3 Y" ELSE DISPLAY "T3 N".
           EXIT PROGRAM.
       END PROGRAM PB5924D.
      *>--- test
      *> id: pb5924-arith-op-spaced-85
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.6.2.2 (cite.py: OK): "must be preceded
      *> by a space and followed by a space"
      *> Every operator, binary and unary, with a space on both sides,
      *> parentheses spaced too: compiles and evaluates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       01  M  PIC 9(3) VALUE 2.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = ( N + 1 ) * 2.
           MOVE N TO N-E
           DISPLAY N-E.
           COMPUTE N = - M + 9.
           MOVE N TO N-E
           DISPLAY N-E.
           COMPUTE N = M ** 3 / 4.
           MOVE N TO N-E
           DISPLAY N-E.
           EXIT PROGRAM.
       END PROGRAM PB5924G.
      *>--- test
      *> id: pb5924-arith-op-unspaced-85
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.2.2 (cite.py: OK): "must be preceded
      *> by a space and followed by a space"
      *> A binary '+' with no space on either side: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = N+1.
           STOP RUN.
      *>--- test
      *> id: pb5924-arith-unary-paren-85
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.2.2 (cite.py: OK): "must be preceded
      *> by a space and followed by a space"
      *> The 1985 text has no parenthesis exception (2023 8.7.1 adds
      *> one): a unary '-' followed by '(' with no space is refused.
      *> Refused COBOL2993 since landed PB5989 (was a DEFECT at mint).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC S9(3) VALUE 5.
       01  M  PIC S9(3) VALUE 2.
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = -(M) + 9.
           STOP RUN.
