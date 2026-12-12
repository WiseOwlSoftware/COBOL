      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_26_2
      *> rules: [1985-FMT-VI.6.26.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.2 (THE SUBTRACT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 C PIC 99 VALUE 10.
       01 D PIC 99 VALUE 0.
       01 E PIC 9 VALUE 0.
       01 G1.
          05 X PIC 99 VALUE 3.
          05 Y PIC 99 VALUE 2.
          05 W PIC 99 VALUE 1.
       01 G2.
          05 X PIC 99 VALUE 10.
          05 Y PIC 99 VALUE 30.
          05 V PIC 99 VALUE 7.
       01  C-E PIC Z9.
       01  B-E PIC X.
       01  D-E PIC Z9.
       01  E-E PIC X.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT A B FROM C
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-SUBTRACT.
           MOVE C TO C-E
           DISPLAY C-E.
           SUBTRACT -9 FROM B
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-SUBTRACT.
           MOVE B TO B-E
           DISPLAY B-E.
           SUBTRACT 1.5 FROM 10 GIVING D E ROUNDED.
           MOVE D TO D-E
           MOVE E TO E-E
           DISPLAY D-E " " E-E.
           SUBTRACT A 1 FROM C GIVING D.
           MOVE D TO D-E
           DISPLAY D-E.
           SUBTRACT CORRESPONDING G1 FROM G2 ROUNDED
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "CORR OK"
           END-SUBTRACT.
           DISPLAY G2.
           SUBTRACT CORR G1 FROM G2.
           DISPLAY G2.
           EXIT PROGRAM.
       END PROGRAM SUBT.
      *>--- test
      *> id: 1985-FMT-VI_6_26_2-not-on-size-error-first
      *> rules: [1985-FMT-VI.6.26.2]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VI.6.26.2 prints SUBTRACT's
      *> [ ON SIZE ERROR imperative-statement-1 ] before its
      *> [ NOT ON SIZE ERROR imperative-statement-2 ], and
      *> §1985:IV.2.1 requires the clauses "in the sequence given in
      *> the general format" (both cite.py --check OK). The program
      *> writes the NOT phrase first, so WiseOwl refuses it at 85 with
      *> COBOL0900 at its ON SIZE ERROR (the free order is ISO/IEC
      *> 1989:2002 Annex F.2's relaxation); a compiler that accepts it
      *> fails. The printed order runs in 1985-FMT-VI_6_26_2
      *> (registrar re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 50.
       01  R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT 2 FROM A NOT ON SIZE ERROR DISPLAY "OK"
               ON SIZE ERROR DISPLAY "SE" END-SUBTRACT
           STOP RUN.
      *>--- test
      *> id: 1985-FMT-VI_6_26_2-function-operand-s3
      *> rules: [1985-FMT-VI.6.26.2, 1985-SR-IV.4.3.8.3.3-4]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VI.6.26.2 writes SUBTRACT's
      *> identifier-1 as an identifier, and §1985:IV.4.3.8.3.3
      *> SR4 says a numeric or integer function "may be used only
      *> in an arithmetic expression" (both cite.py --check OK); an
      *> arithmetic statement's operand is not one. The program writes
      *> FUNCTION INTEGER (2.5) there, so WiseOwl refuses it at 85
      *> with COBOL0900 at the function; a compiler that accepts it
      *> fails (registrar re-read, 2026-11-15; the landed fix is
      *> kb/Work PB5108).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 50.
       01  R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT FUNCTION INTEGER (2.5) FROM A
           STOP RUN.
      *>--- test
      *> id: g85_bf14_06
      *> rules: [1985-GR-VI.6.26.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.4 GR2 - format 2: the operands before FROM are summed,
      *> the sum is subtracted from identifier-2 or literal-2, and the
      *> result is the new content of each identifier-3. L1 fails if C
      *> (after FROM) changes or a receiver is skipped; L2 if the literal
      *> operands are not all subtracted from 20; L3 if C, the minuend and a
      *> receiver, is stored before the difference reaches Y; L4 if a
      *> numeric edited receiver does not get the negative difference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1406.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       01 C PIC 99 VALUE 10.
       01 X PIC 99 VALUE 0.
       01 Y PIC 99 VALUE 0.
       01 ED PIC -9.
       01  X-E PIC Z9.
       01  Y-E PIC Z9.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT A B FROM C GIVING X Y.
           MOVE X TO X-E
           MOVE Y TO Y-E
           MOVE C TO C-E
           DISPLAY "L1 " X-E " " Y-E " " C-E.
           SUBTRACT 1 2 3 FROM 20 GIVING X.
           MOVE X TO X-E
           DISPLAY "L2 " X-E.
           SUBTRACT A B FROM C GIVING C Y.
           MOVE C TO C-E
           MOVE Y TO Y-E
           DISPLAY "L3 " C-E " " Y-E.
           SUBTRACT 5 FROM 3 GIVING ED.
           DISPLAY "L4 " ED.
           EXIT PROGRAM.
       END PROGRAM G85BF1406.
      *>--- test
      *> id: g85_f14_02
      *> rules: [1985-GR-VI.6.26.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.4 GR3 - 'data items in identifier-1 are
      *> subtracted from and stored into corresponding data items in
      *> identifier-2'; correspondence is §1985:VI.6.4.3 (same name and
      *> qualifiers up to the groups, both elementary numeric for
      *> SUBTRACT). X, Y and V OF G pair: B gets 100-5=95, 50-20=30,
      *> 10-3=7. W and Z have no partner, Q OF A and Q OF R OF B differ
      *> in qualifier R, N is alphanumeric: each B item keeps its value
      *> (9, 50, BB) and A is unchanged. Fails if the direction is
      *> reversed (B from A), if a non-pair is touched, or if A is
      *> stored into.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1402.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  X  PIC 9(3).
           05  Y  PIC 9(3).
           05  Z  PIC 9(3).
           05  G.
               10  V  PIC 99.
           05  Q  PIC 99.
           05  N  PIC XX.
       01  B.
           05  X  PIC 9(3).
           05  Y  PIC 9(3).
           05  W  PIC 9(3).
           05  G.
               10  V  PIC 99.
           05  R.
               10  Q  PIC 99.
           05  N  PIC XX.
       01  X-E1 PIC ZZ9.
       01  Y-E1 PIC ZZ9.
       01  W-E1 PIC ZZ9.
       01  V-E1 PIC Z9.
       01  Q-E1 PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO X OF A.
           MOVE 20 TO Y OF A.
           MOVE 7 TO Z OF A.
           MOVE 3 TO V OF G OF A.
           MOVE 1 TO Q OF A.
           MOVE "AA" TO N OF A.
           MOVE 100 TO X OF B.
           MOVE 50 TO Y OF B.
           MOVE 9 TO W OF B.
           MOVE 10 TO V OF G OF B.
           MOVE 50 TO Q OF R OF B.
           MOVE "BB" TO N OF B.
           SUBTRACT CORRESPONDING A FROM B.
           MOVE X OF B TO X-E1
           MOVE Y OF B TO Y-E1
           MOVE W OF B TO W-E1
           MOVE V OF G OF B TO V-E1
           MOVE Q OF R OF B TO Q-E1
           DISPLAY "B " X-E1 " " Y-E1 " " W-E1 " " V-E1
               " " Q-E1 " " N OF B.
           DISPLAY "A " A.
           EXIT PROGRAM.
       END PROGRAM G85F1402.
      *>--- test
      *> id: pb5814_subtract_corresponding_subscript_once_85
      *> rules: [1985-GR-VI.6.26.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5814 - §1985:VI.6.26.4 (THE SUBTRACT STATEMENT, format 3)
      *> states no exception to the general sentence of §1985:IV.4.3.8 as
      *> amended: "any subscripting and reference modification are
      *> evaluated only once as the first operation of the execution of
      *> that statement", so R (I OF B) is identified once, at the start
      *> (D-CORR85; MOVE CORRESPONDING alone is per pair).
      *> TBL holds R(1) = I 0, J 5 and R(2) = I 1, J 7; I OF B starts at 2
      *> and J OF B at 9. Pair I subtracts R(2)'s I, 1, from I OF B, the
      *> subscript of the group operand R (I OF B), leaving 1. Pair J still
      *> reads R(2), J 7, and gives 9 - 7 = 2, so B is "12". Identified
      *> afresh per pair (the defect), pair J would read R(1), J 5, and
      *> print "14".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5185C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  R OCCURS 2 TIMES.
               10  I  PIC 9.
               10  J  PIC 9.
       01  B.
           05  I  PIC 9.
           05  J  PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "0517" TO TBL.
           MOVE 2 TO I OF B.
           MOVE 9 TO J OF B.
           SUBTRACT CORRESPONDING R (I OF B)
               FROM B.
           DISPLAY B.
           EXIT PROGRAM.
       END PROGRAM PB5185C.
      *>--- test
      *> id: 1985-GR-VI_6_26_4-4
      *> rules: [1985-GR-VI.6.26.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.4 GR4 (THE SUBTRACT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBT4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A  PIC 9  VALUE 9.
       77  B  PIC 9  VALUE 9.
       77  C  PIC 99 VALUE 20.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT A B FROM C.
           MOVE C TO C-E
           DISPLAY C-E.
           EXIT PROGRAM.
       END PROGRAM SUBT4.
      *>--- test
      *> id: g85_f14_03
      *> rules: [1985-GR-VI.6.26.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.4 GR4 - 'enough places are carried so as not to
      *> lose significant digits'. L1 (format 1, §1985:VI.6.26.4 GR1):
      *> the sum 9+9=18 needs two places though each operand has one;
      *> 20-18=2 prints 02, a one-place temporary gives 12. L2: the sum
      *> 0.5+0.25=0.75 needs two decimal places though D has one;
      *> 1.00-0.75 = 0.25 (shown through PIC 9.99), a sum kept at D's
      *> scale gives 0.30.
      *> L3 (format 2, §1985:VI.6.26.4 GR2): 1000-999=1 into PIC 9; an
      *> intermediate held at the receiver's one place loses 1000. L4:
      *> 100-(9+9)=82 into PIC 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1403.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A  PIC 9    VALUE 9.
       77  B  PIC 9    VALUE 9.
       77  C  PIC 99   VALUE 20.
       77  D  PIC 9V9  VALUE 0.5.
       77  E  PIC V99  VALUE .25.
       77  F  PIC 9V99 VALUE 1.
       77  G  PIC 9.
       77  H  PIC 99.
       77  FE PIC 9.99.
       01  C-E PIC Z9.
       01  G-E PIC X.
       01  H-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT A B FROM C.
           MOVE C TO C-E
           DISPLAY "L1 " C-E.
           SUBTRACT D E FROM F.
           MOVE F TO FE.
           DISPLAY "L2 " FE.
           SUBTRACT 999 FROM 1000 GIVING G.
           MOVE G TO G-E
           DISPLAY "L3 " G-E.
           SUBTRACT A B FROM 100 GIVING H.
           MOVE H TO H-E
           DISPLAY "L4 " H-E.
           EXIT PROGRAM.
       END PROGRAM G85F1403.
      *>--- test
      *> id: 1985-GR-VI_6_26_4-5
      *> rules: [1985-GR-VI.6.26.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.4 GR5 (THE SUBTRACT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1SUB.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC S9V99 VALUE 2.
       01  A2 PIC S9V99 VALUE 0.
       01  B1 PIC S99 VALUE -50.
       01  C1 PIC S99 VALUE 15.
       01  IX PIC 9 VALUE 3.
       01  TBL.
           05  T PIC 99 OCCURS 3 TIMES.
       01  G1.
           05  P PIC 99 VALUE 7.
           05  Q PIC 99 VALUE 60.
           05  S PIC 99 VALUE 5.
           05  R PIC X VALUE "X".
       01  G2.
           05  S PIC S99 VALUE 20.
           05  Q PIC S99 VALUE -50.
           05  P PIC S99 VALUE 30.
           05  R PIC X VALUE "Y".
       01  ED PIC -9.99.
       01  E2 PIC -99.
       01  IX-E PIC X.
       01  T-E1 PIC Z9.
       01  T-E2 PIC Z9.
       01  T-E3 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT 1.255 FROM A1 ROUNDED A2 ROUNDED.
           MOVE A1 TO ED.
           DISPLAY "A1=" ED.
           MOVE A2 TO ED.
           DISPLAY "A2=" ED.
           SUBTRACT 2.5 1 FROM 10 GIVING E2 ROUNDED ED.
           DISPLAY "E2=" E2 " ED=" ED.
           SUBTRACT 60 FROM B1 C1
               ON SIZE ERROR DISPLAY "SIZE ERROR 1"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR 1"
           END-SUBTRACT.
           MOVE B1 TO E2.
           DISPLAY "B1=" E2.
           MOVE C1 TO E2.
           DISPLAY "C1=" E2.
           MOVE 10 TO T (1).
           MOVE 20 TO T (2).
           MOVE 30 TO T (3).
           SUBTRACT 1 FROM IX T (IX).
           MOVE IX TO IX-E
           MOVE T (1) TO T-E1
           MOVE T (2) TO T-E2
           MOVE T (3) TO T-E3
           DISPLAY "IX=" IX-E " T=" T-E1 " " T-E2 " " T-E3.
           SUBTRACT CORRESPONDING G1 FROM G2
               ON SIZE ERROR DISPLAY "SIZE ERROR 2"
           END-SUBTRACT.
           MOVE P OF G2 TO E2.
           DISPLAY "P=" E2.
           MOVE Q OF G2 TO E2.
           DISPLAY "Q=" E2.
           MOVE S OF G2 TO E2.
           DISPLAY "S=" E2.
           DISPLAY "R=" R OF G2.
           IF IX = 2
               SUBTRACT 1 FROM C1
                   ON SIZE ERROR DISPLAY "SIZE ERROR 3"
               END-SUBTRACT
               DISPLAY "AFTER END-SUBTRACT"
           END-IF.
           MOVE C1 TO E2.
           DISPLAY "C1=" E2.
           EXIT PROGRAM.
       END PROGRAM C1SUB.
