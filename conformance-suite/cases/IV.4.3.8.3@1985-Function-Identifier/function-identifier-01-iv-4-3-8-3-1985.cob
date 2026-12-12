      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IV_4_3_8_3_2
      *> rules: [1985-FMT-IV.4.3.8.3.2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.3.2 (Function-Identifier). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FUNCID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(6) VALUE "abcdef".
       01  WS-N PIC 9(3).
       01  WS-Y PIC X(4).
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION UPPER-CASE (WS-A).
           DISPLAY FUNCTION UPPER-CASE (WS-A) (2:3).
           COMPUTE WS-N = FUNCTION MAX (3 7 5).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           MOVE FUNCTION CURRENT-DATE (1:4) TO WS-Y.
           IF WS-Y IS NUMERIC
               DISPLAY "YEAR NUMERIC"
           ELSE
               DISPLAY "YEAR NOT NUMERIC".
           EXIT PROGRAM.
       END PROGRAM FUNCID.
      *>--- test
      *> id: pb5163-empty-argument-list-85
      *> rules: [1985-FMT-IV.4.3.8.3.2, 1985-SR-IV.4.2.1-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5163: §1985:IV.4.3.8.3.2 writes the parentheses of a
      *> function-identifier only around a braced { argument-1 } ...,
      *> and "one of the options contained within the braces must be
      *> either explicitly specified or implicitly selected"
      *> (§1985:IV.2.1.4); "parentheses may appear only in balanced
      *> pairs of left and right parentheses delimiting subscripts, a
      *> list of function arguments" (§1985:IV.4.2.1 SR4). An empty
      *> list is refused at 85 with COBOL0900 and accepted from 2002
      *> (cases/8.4.3.2-Function-identifier/pb5163_empty_argument_list_
      *> 2002). The argument-less form is FUNCTION CURRENT-DATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5163R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC X(21).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE () TO D.
           DISPLAY D (1:2).
           STOP RUN.
      *>--- test
      *> id: g85_bf04_03
      *> rules: [1985-GR-IV.4.3.8.3.4-1, 1985-GR-IV.4.3.8.3.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MAX) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.23.4
      *> RV1). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1985:IV.4.3.8.3.4 GR1 - the function definition fixes the
      *> class
      *> §1985:IV.4.3.8.3.4 GR2 - arguments left to right, nesting
      * GR1 lines (UC, UCLEN, MAX, MAXLEN, MOD, NUMVAL, IMAX): UPPER-
      * CASE is alphanumeric of the argument's length (A.2.44): [ABCDE
      * ], 5. MAX of alphanumeric arguments is alphanumeric and "the
      * size of the returned value is the same as the size of the
      * selected argument-1" (A.2.23.4 RV3): "ZZ" > "ABC" ("ZZ " against
      * "ABC"), so [ZZ ...] and length 2 (a fixed-size result answers
      * 3). MOD is integer: 17 mod 5 + 1 = 3. NUMVAL is numeric: 12.50 *
      * 2 = 25.00. MAX of all-integer arguments is integer: +0007. GR2
      * lines: NEST, REV2 and EXPR evaluate an argument that is itself a
      * function-identifier, the same function (MAX(MAX(1 9) 4) = 9,
      * REVERSE(REVERSE("ABC")) = ABC) and an expression containing one
      * (MOD(LENGTH("ABCDEFG") + 3, 4) = 10 mod 4 = 2). ORDER pins the
      * left-to-right order through RANDOM's state (A.2.35.3 AR4,
      * A.2.35.4 RV2): after RANDOM(11), MEAN(RANDOM(7) RANDOM RANDOM)
      * evaluated left to right sees the first three numbers of seed 7,
      * the same three W-A, W-B, W-C get below, so the means agree.
      * Right to left, the two seedless references continue seed 11's
      * sequence and only one number comes from seed 7: ORDER=OTHER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0403.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X10 PIC X(10).
       01 W-N4 PIC 9(4).
       01 W-D PIC 99V99.
       01 W-DE PIC Z9.99.
       01 W-S PIC S9(4) SIGN LEADING SEPARATE.
       01 W-R0 PIC V9(15).
       01 W-A PIC V9(15).
       01 W-B PIC V9(15).
       01 W-C PIC V9(15).
       01 W-M1 PIC V9(15).
       01 W-M2 PIC V9(15).
       01 W-DF PIC S9V9(15).
       01  W-N4-E PIC ZZZ9.
       01  W-S-E PIC +9999.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION UPPER-CASE ("abcde") TO W-X10.
           DISPLAY "UC=[" W-X10 "]".
           COMPUTE W-N4 =
               FUNCTION LENGTH (FUNCTION UPPER-CASE ("abcde")).
           MOVE W-N4 TO W-N4-E
           DISPLAY "UCLEN=" W-N4-E.
           MOVE FUNCTION MAX ("ZZ" "ABC") TO W-X10.
           DISPLAY "MAX=[" W-X10 "]".
           COMPUTE W-N4 = FUNCTION LENGTH (FUNCTION MAX ("ZZ" "ABC")).
           MOVE W-N4 TO W-N4-E
           DISPLAY "MAXLEN=" W-N4-E.
           COMPUTE W-N4 = FUNCTION MOD (17 5) + 1.
           MOVE W-N4 TO W-N4-E
           DISPLAY "MOD=" W-N4-E.
           COMPUTE W-D = FUNCTION NUMVAL ("12.50") * 2.
           MOVE W-D TO W-DE.
           DISPLAY "NUMVAL=" W-DE.
           COMPUTE W-S = FUNCTION MAX (3 -8 7).
           MOVE W-S TO W-S-E
           DISPLAY "IMAX=" W-S-E.
           COMPUTE W-S = FUNCTION MAX (FUNCTION MAX (1 9) 4).
           MOVE W-S TO W-S-E
           DISPLAY "NEST=" W-S-E.
           MOVE FUNCTION REVERSE (FUNCTION REVERSE ("ABC")) TO W-X10.
           DISPLAY "REV2=[" W-X10 "]".
           COMPUTE W-N4 =
               FUNCTION MOD (FUNCTION LENGTH ("ABCDEFG") + 3, 4).
           MOVE W-N4 TO W-N4-E
           DISPLAY "EXPR=" W-N4-E.
           COMPUTE W-R0 = FUNCTION RANDOM (11).
           COMPUTE W-M1 = FUNCTION MEAN (FUNCTION RANDOM (7)
               FUNCTION RANDOM FUNCTION RANDOM).
           COMPUTE W-A = FUNCTION RANDOM (7).
           COMPUTE W-B = FUNCTION RANDOM.
           COMPUTE W-C = FUNCTION RANDOM.
           COMPUTE W-M2 = FUNCTION MEAN (W-A W-B W-C).
           COMPUTE W-DF = W-M1 - W-M2.
           IF W-DF < 0.0000001 AND W-DF > -0.0000001
               DISPLAY "ORDER=LEFT-TO-RIGHT"
           ELSE
               DISPLAY "ORDER=OTHER"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85BF0403.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_3_3-1
      *> rules: [1985-SR-IV.4.3.8.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.3.3 SR1 (Function-Identifier). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC 9(2) VALUE 7.
       01  WS-TXT PIC X(4) VALUE "abcd".
       01  WS-N   PIC 9(3) VALUE 0.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION UPPER-CASE (WS-TXT).
           DISPLAY FUNCTION UPPER-CASE ("xyz").
           COMPUTE WS-N = FUNCTION MAX (WS-A * 2 + 1, 9).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION MAX (WS-A, 3).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           EXIT PROGRAM.
       END PROGRAM FNARG.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_3_3-2
      *> rules: [1985-SR-IV.4.3.8.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.3.3 SR2 (Function-Identifier). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1629 there; a compiler that accepts it
      *> fails. Placed from written and run by the witness-drafting pass
      *> (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNREFM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC X(5) VALUE "hello".
       01  N1 PIC 9(2) VALUE 17.
       01  N2 PIC 9(2) VALUE 5.
       01  W1 PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY FUNCTION UPPER-CASE (A1) (2:3).
           COMPUTE W1 = FUNCTION MOD (N1 N2) (1:1).
           DISPLAY W1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_3_3-3
      *> rules: [1985-SR-IV.4.3.8.3.3-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.3.3 SR3 (Function-Identifier). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNIDENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TXT PIC X(5) VALUE "abcde".
       01  WS-OUT PIC X(5).
       01  WS-STR PIC X(10) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (WS-TXT) TO WS-OUT.
           DISPLAY WS-OUT.
           DISPLAY FUNCTION REVERSE (WS-TXT).
           IF FUNCTION UPPER-CASE (WS-TXT) = "ABCDE"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL".
           STRING FUNCTION REVERSE (WS-TXT) DELIMITED BY SIZE
                  FUNCTION UPPER-CASE (WS-TXT) DELIMITED BY SIZE
               INTO WS-STR.
           DISPLAY WS-STR.
           EXIT PROGRAM.
       END PROGRAM FNIDENT.
      *>--- test
      *> id: g85_f04_08
      *> rules: [1985-SR-IV.4.3.8.3.3-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.3.3 SR3 - "A function-identifier which references
      *> an alphanumeric function may be specified anywhere in the general
      *> formats that an identifier is permitted" except as a receiving
      *> operand or where the item's characteristics are required. Each
      *> leg places an alphanumeric function where a sending identifier is
      *> permitted (UPPER-CASE, LOWER-CASE and REVERSE): V, the
      *> subject of EVALUATE; U, the sending item of UNSTRING; I, the
      *> inspected item of INSPECT TALLYING (only counted, never changed);
      *> N, the argument of another function (§1985:IV.4.3.8.3.3 SR1 allows
      *> an identifier as argument); D, a STRING delimiter. With W-TXT =
      *> "abc-de": V matches WHEN "ABC-DE"; U splits "ABC-DE" at "-" into
      *> ABC and DE; I counts one "-"; N reverses the upper-cased text to
      *> "ED-CBA"; D copies "ab", W-TXT up to the delimiter FUNCTION
      *> LOWER-CASE (W-C), which is "c". A compiler that
      *> refused a function in any of these places fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0408.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-TXT  PIC X(6) VALUE "abc-de".
       01  W-C    PIC X VALUE "c".
       01  W-P1   PIC X(6) VALUE SPACES.
       01  W-P2   PIC X(6) VALUE SPACES.
       01  W-N    PIC 99 VALUE 0.
       01  W-S    PIC X(6) VALUE SPACES.
       01  W-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE FUNCTION UPPER-CASE (W-TXT)
               WHEN "ABC-DE"
               DISPLAY "V MATCH"
               WHEN OTHER
               DISPLAY "V NO MATCH"
           END-EVALUATE.
           UNSTRING FUNCTION UPPER-CASE (W-TXT) DELIMITED BY "-"
               INTO W-P1 W-P2
           END-UNSTRING.
           DISPLAY "U [" W-P1 "][" W-P2 "]".
           INSPECT FUNCTION UPPER-CASE (W-TXT)
               TALLYING W-N FOR ALL "-".
           MOVE W-N TO W-N-E
           DISPLAY "I " W-N-E.
           DISPLAY "N "
               FUNCTION REVERSE (FUNCTION UPPER-CASE (W-TXT)).
           STRING W-TXT DELIMITED BY FUNCTION LOWER-CASE (W-C)
               INTO W-S
           END-STRING.
           DISPLAY "D [" W-S "]".
           EXIT PROGRAM.
       END PROGRAM G85F0408.
      *>--- test
      *> id: g85_x02
      *> rules: [1985-SR-IV.4.3.8.3.3-4]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.8.3.3 SR4: "A function-identifier which references
      *> an integer or numeric function may be used only in an
      *> arithmetic expression". ORD is an integer function (the
      *> permitted uses of 1989-GR-A.2.3-3 are pinned by g85_x43, not
      *> here), and MOVE's sending
      *> operand (line 9 of the program below) is identifier-1, not an
      *> arithmetic expression. WiseOwl refuses line 9 at 85 with
      *> COBOL0900; a compiler that accepts it fails. Line 8, the same
      *> function on COMPUTE's right side, is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85X02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 999 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = FUNCTION ORD ("A").
           MOVE FUNCTION ORD ("A") TO N.
           STOP RUN.
