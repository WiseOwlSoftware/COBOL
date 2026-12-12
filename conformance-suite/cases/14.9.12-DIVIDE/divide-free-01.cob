*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb134-divide-by-no-giving
*> rules: [FMT-14.9.12.2]
*> portable: unverified
*>---
      *> kb/Work PB134 - the ONE Format-2/Format-1 arithmetic operand discipline (COBOL1689): the
      *> GIVING forms print ONE sending operand with no ROUNDED; the non-GIVING forms print receiving
      *> identifiers only; every BY form of DIVIDE prints GIVING. The old binders silently dropped the
      *> extra operands / the ROUNDED, or crashed (DIVIDE's targets.Max on empty receivers).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A BY B.
           STOP RUN.
*>--- test
*> id: pb134-divide-extra-into
*> rules: [FMT-14.9.12.2]
*> portable: unverified
*>---
      *> kb/Work PB134 - the ONE Format-2/Format-1 arithmetic operand discipline (COBOL1689): the
      *> GIVING forms print ONE sending operand with no ROUNDED; the non-GIVING forms print receiving
      *> identifiers only; every BY form of DIVIDE prints GIVING. The old binders silently dropped the
      *> extra operands / the ROUNDED, or crashed (DIVIDE's targets.Max on empty receivers).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B C GIVING D
           STOP RUN.
*>--- test
*> id: pb134-divide-into-literal
*> rules: [FMT-14.9.12.2]
*> portable: unverified
*>---
      *> kb/Work PB134 - the ONE Format-2/Format-1 arithmetic operand discipline (COBOL1689): the
      *> GIVING forms print ONE sending operand with no ROUNDED; the non-GIVING forms print receiving
      *> identifiers only; every BY form of DIVIDE prints GIVING. The old binders silently dropped the
      *> extra operands / the ROUNDED, or crashed (DIVIDE's targets.Max on empty receivers).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO 10.
           STOP RUN.
*>--- test
*> id: pb134-divide-into-rounded
*> rules: [FMT-14.9.12.2]
*> portable: unverified
*>---
      *> kb/Work PB134 - the ONE Format-2/Format-1 arithmetic operand discipline (COBOL1689): the
      *> GIVING forms print ONE sending operand with no ROUNDED; the non-GIVING forms print receiving
      *> identifiers only; every BY form of DIVIDE prints GIVING. The old binders silently dropped the
      *> extra operands / the ROUNDED, or crashed (DIVIDE's targets.Max on empty receivers).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B ROUNDED GIVING D
           STOP RUN.
*>--- test
*> id: pb134-divide-remainder-no-giving
*> rules: [FMT-14.9.12.2]
*> portable: unverified
*>---
      *> kb/Work PB134 second pass - the remaining non-format shapes (COBOL1689): no ADD/SUBTRACT
      *> format prints operands with both phrases absent; DIVIDE's REMAINDER formats print GIVING with
      *> exactly ONE quotient (14.9.12.2 Formats 4-5 / SR6). Each was a RUNTIME loud before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B REMAINDER R
           STOP RUN.
*>--- test
*> id: pb134-divide-two-quotients
*> rules: [FMT-14.9.12.2]
*> portable: unverified
*>---
      *> kb/Work PB134 second pass - the remaining non-format shapes (COBOL1689): no ADD/SUBTRACT
      *> format prints operands with both phrases absent; DIVIDE's REMAINDER formats print GIVING with
      *> exactly ONE quotient (14.9.12.2 Formats 4-5 / SR6). Each was a RUNTIME loud before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB134N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A INTO B GIVING C D REMAINDER R
           STOP RUN.
*>--- test
*> id: l1-divide-arithmetic-standard-binary
*> rules: [GR-14.9.12.4-1, GR-14.9.12.4-7]
*> portable: unverified
*>---
      *> ISO §2023:14.9.12.4 GR1 and GR7 each name THREE arithmetic modes: "When native arithmetic is in
      *> effect …  When standard-decimal arithmetic, or standard-binary arithmetic is in effect …".
      *> (cite.py --check 14.9.12.4 "When native arithmetic is in effect, the quotient is the result of
      *> dividing the dividend by the divisor" -> OK, General rules 1.)
      *>
      *> THE THIRD MODE IS DECLINED, AND THE DECLINE IS WHAT THIS FIXTURE PINS. ARITHMETIC IS
      *> STANDARD-BINARY is a processor-dependent language element (Annex A.3 item 2) for which §2023:4.2.6
      *> permits an implementor not to claim support, and docs/CONFORMANCE.md §2 row 2 records it "Not
      *> claimed"; §2023:8.8.1.4.1 NOTE 1 / Annex F.2 item 3 also make it obsolete. The requirement a decline
      *> carries is that it be LOUD: an unclaimed mode must be refused by name, never accepted and
      *> silently computed in some other mode. So this program shall be REJECTED with COBOL0806 at
      *> every edition where the clause exists (2014+; arithmetic-standard-binary-2014).
      *>
      *> WITHOUT THIS FIXTURE the standard-binary sentence of GR1 and GR7 would be neither implemented nor
      *> witnessed — the shape that keeps a row PARTIAL forever. With it, the sentence is UNREACHABLE
      *> rather than unverified, which is the same disposition GR-8.8.1.2-6 already carries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DIVSB.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-QC PIC 9(3).
       01 W-RC PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 7 INTO 100 GIVING W-QC REMAINDER W-RC
           DISPLAY "C=" W-QC " " W-RC
           STOP RUN.
*>--- test
*> id: l1_divide_quotient_remainder_standard_decimal
*> rules: [GR-14.9.12.4-1, GR-14.9.12.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:14.9.12.4 GR1 second sentence — "When standard-decimal arithmetic, or standard-binary
      *> arithmetic is in effect, the quotient … is the result of the arithmetic expression
      *> (dividend / divisor)". GR7's second sentence says the same for
      *> (dividend − (subsidiary-quotient * divisor)).
      *> (cite.py --check 14.9.12.4 "When native arithmetic is in effect, the quotient is the result of
      *> dividing the dividend by the divisor" -> OK, General rules 1; --check 14.9.12.4 "the remainder is
      *> the result of multiplying the subsidiary quotient and the divisor and subtracting the product
      *> from the dividend" -> OK, General rules 7. Both rules carry BOTH mode sentences.)
      *>
      *> WHY THE TWIN EXISTS. GR1 and GR7 each state the operation TWICE — once for native arithmetic and
      *> once for the standard modes — and the two sentences are separate obligations: under a standard
      *> mode the quotient is the value of an ARITHMETIC EXPRESSION evaluated per §2023:8.8.1.5 on the standard
      *> decimal intermediate data item, not a division performed at the receiver's own scale. Testing
      *> only the native sentence leaves half of each rule unwitnessed, which is exactly what left these
      *> two inventory rows PARTIAL.
      *>
      *> DERIVED VALUES — IDENTICAL TO THE NATIVE TWIN, AND THAT IS THE POINT. §2023:8.8.1.5's intermediate
      *> carries 34 significant digits, so for these operands the standard-mode expression value and the
      *> native quotient agree to far beyond the receivers' precision, and §2023:14.7.7 GR3 then applies the
      *> SAME truncation or ROUNDED transfer. A difference on any line would mean the mode had changed the
      *> ANSWER, which neither sentence permits:
      *>   A=3333   10 / 3 truncated at three fraction digits.
      *>   B=13     100 / 8 = 12.5, ROUNDED nearest-away-from-zero.
      *>   C=014 002   quotient 14, remainder 100 − 14 × 7 = 2.
      *>   D=333 001   quotient 3.33, remainder 10 − 3.33 × 3 = 0.01.
      *>   E=67 020    stored quotient ROUNDED to 6.7; subsidiary quotient TRUNCATED to 6.6 (GR6c);
      *>               remainder 20 − 6.6 × 3 = 0.20.
      *> The native twin is conformance:cases/14.9.12-DIVIDE/l1_divide_quotient_remainder_native, which also carries GR1's
      *> §2023:14.7.5 division-by-zero leg; the composite-expression consumers of the standard-decimal
      *> intermediate are pinned separately by conformance:cases/14.9.12-DIVIDE/pb84_standard_decimal_intermediate_consumers.
      *>
      *> EDITION. ARITHMETIC IS STANDARD-DECIMAL is the 2014 clause of the OPTIONS paragraph
      *> (arithmetic-standard-decimal-2014); the version matrix owns the gate below it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DIVSD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-QA PIC 9V999.
       01 W-QB PIC 9(2).
       01 W-QC PIC 9(3).
       01 W-RC PIC 9(3).
       01 W-QD PIC 9V99.
       01 W-RD PIC 9V99.
       01 W-QE PIC 9V9.
       01 W-RE PIC 9V99.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 3 INTO 10 GIVING W-QA
           DISPLAY "A=" W-QA
           DIVIDE 8 INTO 100 GIVING W-QB ROUNDED
           DISPLAY "B=" W-QB
           DIVIDE 7 INTO 100 GIVING W-QC REMAINDER W-RC
           DISPLAY "C=" W-QC " " W-RC
           DIVIDE 3 INTO 10 GIVING W-QD REMAINDER W-RD
           DISPLAY "D=" W-QD " " W-RD
           DIVIDE 3 INTO 20 GIVING W-QE ROUNDED REMAINDER W-RE
           DISPLAY "E=" W-QE " " W-RE
           GOBACK.
END PROGRAM L1DIVSD.
*>--- test
*> id: pb84_standard_decimal_intermediate_consumers
*> rules: [GR-14.9.12.4-1, GR-14.9.12.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB84 — the STANDARD-DECIMAL twin. Under ARITHMETIC IS
      *> STANDARD-DECIMAL every arithmetic expression is an SDIDI intermediate
      *> (§2023:8.8.1.5.2), so the same consumers — the sign condition (§2023:8.8.4.7),
      *> SET pointer UP/DOWN BY (§2023:14.9.39 Format 10), ALLOCATE … CHARACTERS
      *> (§2023:14.9.3), CALL … BY VALUE (§2023:14.9.4), INVOKE … BY CONTENT (§2023:14.9.23),
      *> and DIVIDE … REMAINDER over a float sender (§2023:14.9.12.4 GR7, PB85) —
      *> were Roslyn errors on every expression here before the ONE landing.
      *> Expected values are exact: 12 × 5 − 60 = 0; 12 / 5 = 2.4 > 0; 5 − 12
      *> < 0; 12 / 8 − 1.5 = 0 exactly on the SDIDI; 12 / 8 = 1.5; 7.5 / 2 →
      *> quotient 3, remainder 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB84STDDEC.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB84SDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O   USAGE OBJECT REFERENCE CPB84SDX.
       01 A   PIC 9(4) VALUE 12.
       01 B   PIC 9(4) VALUE 5.
       01 F   USAGE FLOAT-LONG VALUE 7.5.
       01 Q   PIC 9(4).
       01 R   PIC 9(4)V99.
       01 P   USAGE POINTER.
       01 P2  USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           IF A * B - 60 IS ZERO DISPLAY "S1 ZERO"
              ELSE DISPLAY "S1 WRONG" END-IF.
           IF A / B IS POSITIVE DISPLAY "S2 POSITIVE"
              ELSE DISPLAY "S2 WRONG" END-IF.
           IF B - A IS NEGATIVE DISPLAY "S3 NEGATIVE"
              ELSE DISPLAY "S3 WRONG" END-IF.
           IF A / 8 - 1.5 IS ZERO DISPLAY "S4 ZERO"
              ELSE DISPLAY "S4 WRONG" END-IF.
           IF A / 8 - 1.5 IS NOT POSITIVE DISPLAY "S5 NOT POSITIVE"
              ELSE DISPLAY "S5 WRONG" END-IF.
           ALLOCATE 10 CHARACTERS RETURNING P.
           SET P2 TO P.
           SET P UP BY A + 1.
           IF P NOT = P2 DISPLAY "S6 MOVED" ELSE DISPLAY "S6 WRONG" END-IF.
           SET P DOWN BY A + 1.
           IF P = P2 DISPLAY "S6 BACK" ELSE DISPLAY "S6 WRONG" END-IF.
           FREE P2.
           ALLOCATE A * 2 CHARACTERS RETURNING P.
           IF P NOT = NULL DISPLAY "S7 ALLOCATED"
              ELSE DISPLAY "S7 WRONG" END-IF.
           FREE P.
           CALL "PB84SDSUB" AS NESTED USING BY VALUE A / 8.
           CALL "PB84SDSUB" AS NESTED USING BY VALUE (A * B + 1).
           INVOKE CPB84SDX "NEW" RETURNING O.
           INVOKE O "TAKEN" USING BY CONTENT A * B + 1.
           INVOKE O "TAKEF" USING BY CONTENT A / 8.
           DIVIDE F BY 2 GIVING Q REMAINDER R.
           DISPLAY "S10 Q=" Q " R=" R.
           DIVIDE A BY B GIVING Q REMAINDER R.
           DISPLAY "S11 Q=" Q " R=" R.
           GOBACK.

      *> kb/Work PB131 - AS NESTED requires CONTAINMENT (§2023:14.9.4.3 SR15 sentence 2, enforced at bind).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB84SDSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4)V9(4).
       PROCEDURE DIVISION USING BY VALUE V.
           DISPLAY "SUB V=" V.
           GOBACK.
       END PROGRAM PB84SDSUB.
       END PROGRAM PB84STDDEC.

       IDENTIFICATION DIVISION.
       CLASS-ID. CPB84SDX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(6).
       PROCEDURE DIVISION USING P.
       M.
           DISPLAY "N=[" P "]".
       END METHOD TAKEN.
       METHOD-ID. TAKEF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9V99.
       PROCEDURE DIVISION USING P.
       M.
           DISPLAY "F=[" P "]".
       END METHOD TAKEF.
       END OBJECT.
       END CLASS CPB84SDX.
*>--- test
*> id: pb2923_divide_remainder_float_edited
*> rules: [GR-14.9.12.4-5, GR-14.9.12.4-6, GR-14.9.12.4-7]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB2923 - DIVIDE ... GIVING identifier-3 REMAINDER identifier-4 WHEN IDENTIFIER-3 IS A FLOATING-POINT
      *> NUMERIC-EDITED ITEM (PIC +9.99E+99: a three-digit significand and an exponent). Native arithmetic.
      *>
      *> 14.9.12.4 6) b): "The quotient is then formed as specified in General rule 1 and stored in identifier-3 as
      *> specified in 14.7.7" - the REMAINDER phrase does not change what identifier-3 holds. 6) c): "a subsidiary
      *> quotient is developed that is signed and derived from the quotient by truncation of digits at the least
      *> significant end and that has the same number of digits and the same decimal point location as the data item
      *> referenced by identifier-3". A floating-point numeric-edited item has no fixed decimal point; its value is a
      *> significand of three digits, normalized so its leading digit is nonzero (14.6.8.4 1)), at an exponent, so the
      *> subsidiary quotient is the quotient truncated to THREE significant digits at its own exponent. 7): "the
      *> remainder is the result of multiplying the subsidiary quotient and the divisor and subtracting the product
      *> from the dividend".
      *>
      *> Worked by hand (quotient -> stored FE; subsidiary quotient; remainder = dividend - subsidiary * divisor):
      *>   A1  1 / 3E24       -> +3.33E-25 ; 3.33E-25 ; 1 - 3.33E-25 * 3E24 = 1 - 0.999 = 0.001 -> PIC 9V99: 0.00
      *>   A2  10 / 3         -> +3.33E+00 ; 3.33     ; 10 - 9.99    = 0.01
      *>   A3  1000 / 3       -> +3.33E+02 ; 333      ; 1000 - 999   = 1
      *>   A4  1 / 3000       -> +3.33E-04 ; 0.000333 ; 1 - 0.999    = 0.001
      *>   A5  -10 / 3        -> -3.33E+00 ; -3.33    ; -10 - (-9.99) = -0.01
      *>   A6  2 / 3 ROUNDED  -> +6.67E-01 (14.7.4.3 4) rounds the STORED value) ; the subsidiary quotient is TRUNCATED,
      *>                         6.66E-01 ; 2 - 1.998 = 0.002
      *>   A7  DIVIDE 3 INTO 10 (Format 5) is A2
      *>   A8  0 / 3          -> +0.00E+00 ; 0 ; 0
      *>   A9  5E12 / 1 into +9.99E+9: the quotient is farther from zero than the item can hold, so the size
      *>       error condition exists (14.7.5 case 3); with the SIZE ERROR phrase "the values of all of the
      *>       resultant data items remain unchanged" and 6) c) stores identifier-4 only "if the size error
      *>       condition is not raised": both keep their sentinels.
      *> Each leg fails on the old compiler: A1 and A4 took the mask's fixed hint as a decimal point location, so
      *> the subsidiary quotient was 0 (A1: remainder 1.00, the whole dividend) and the quotient STORED was the
      *> truncated one (A1 +0.00E+00, A4 +3.30E-04); A2, A3 and A5 truncated the subsidiary quotient at 5 places
      *> (a remainder of 0.00001 where the rule gives 0.01, 1 and -0.01).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2923FE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FE   PIC +9.99E+99.
       01 FE1  PIC +9.99E+9.
       01 HUGE PIC 9(25) VALUE 3000000000000000000000000.
       01 BIG  PIC 9(13) VALUE 5000000000000.
       01 R2   PIC 9V99.
       01 R5   PIC S9(5)V9(6) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 1 BY HUGE GIVING FE ROUNDED REMAINDER R2.
           DISPLAY "A1 [" FE "] [" R2 "]".
           DIVIDE 10 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A2 [" FE "] [" R5 "]".
           DIVIDE 1000 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A3 [" FE "] [" R5 "]".
           DIVIDE 1 BY 3000 GIVING FE REMAINDER R5.
           DISPLAY "A4 [" FE "] [" R5 "]".
           DIVIDE -10 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A5 [" FE "] [" R5 "]".
           DIVIDE 2 BY 3 GIVING FE ROUNDED REMAINDER R5.
           DISPLAY "A6 [" FE "] [" R5 "]".
           DIVIDE 3 INTO 10 GIVING FE REMAINDER R5.
           DISPLAY "A7 [" FE "] [" R5 "]".
           DIVIDE 0 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A8 [" FE "] [" R5 "]".
           MOVE 2 TO FE1.
           MOVE 7 TO R5.
           DIVIDE BIG BY 1 GIVING FE1 REMAINDER R5
               ON SIZE ERROR DISPLAY "A9 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "A9 WRONG - NO SIZE ERROR".
           DISPLAY "A9 [" FE1 "] [" R5 "]".
           GOBACK.
       END PROGRAM PB2923FE.
*>--- test
*> id: pb2923_divide_remainder_float_edited_standard_decimal
*> rules: [GR-14.9.12.4-5, GR-14.9.12.4-6, GR-14.9.12.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB2923 - DIVIDE ... GIVING identifier-3 REMAINDER identifier-4 WHEN IDENTIFIER-3 IS A FLOATING-POINT
      *> NUMERIC-EDITED ITEM (PIC +9.99E+99: a three-digit significand and an exponent). ARITHMETIC IS STANDARD-DECIMAL (the SDIDI twin of pb2923_divide_remainder_float_edited; the same values: the quotient and
      *> the remainder are SDIDI expressions, 14.9.12.4 1) and 7)).
      *>
      *> 14.9.12.4 6) b): "The quotient is then formed as specified in General rule 1 and stored in identifier-3 as
      *> specified in 14.7.7" - the REMAINDER phrase does not change what identifier-3 holds. 6) c): "a subsidiary
      *> quotient is developed that is signed and derived from the quotient by truncation of digits at the least
      *> significant end and that has the same number of digits and the same decimal point location as the data item
      *> referenced by identifier-3". A floating-point numeric-edited item has no fixed decimal point; its value is a
      *> significand of three digits, normalized so its leading digit is nonzero (14.6.8.4 1)), at an exponent, so the
      *> subsidiary quotient is the quotient truncated to THREE significant digits at its own exponent. 7): "the
      *> remainder is the result of multiplying the subsidiary quotient and the divisor and subtracting the product
      *> from the dividend".
      *>
      *> Worked by hand (quotient -> stored FE; subsidiary quotient; remainder = dividend - subsidiary * divisor):
      *>   A1  1 / 3E24       -> +3.33E-25 ; 3.33E-25 ; 1 - 3.33E-25 * 3E24 = 1 - 0.999 = 0.001 -> PIC 9V99: 0.00
      *>   A2  10 / 3         -> +3.33E+00 ; 3.33     ; 10 - 9.99    = 0.01
      *>   A3  1000 / 3       -> +3.33E+02 ; 333      ; 1000 - 999   = 1
      *>   A4  1 / 3000       -> +3.33E-04 ; 0.000333 ; 1 - 0.999    = 0.001
      *>   A5  -10 / 3        -> -3.33E+00 ; -3.33    ; -10 - (-9.99) = -0.01
      *>   A6  2 / 3 ROUNDED  -> +6.67E-01 (14.7.4.3 4) rounds the STORED value) ; the subsidiary quotient is TRUNCATED,
      *>                         6.66E-01 ; 2 - 1.998 = 0.002
      *>   A7  DIVIDE 3 INTO 10 (Format 5) is A2
      *>   A8  0 / 3          -> +0.00E+00 ; 0 ; 0
      *>   A9  5E12 / 1 into +9.99E+9: the quotient is farther from zero than the item can hold, so the size
      *>       error condition exists (14.7.5 case 3); with the SIZE ERROR phrase "the values of all of the
      *>       resultant data items remain unchanged" and 6) c) stores identifier-4 only "if the size error
      *>       condition is not raised": both keep their sentinels.
      *> Each leg fails on the old compiler: A1 and A4 took the mask's fixed hint as a decimal point location, so
      *> the subsidiary quotient was 0 (A1: remainder 1.00, the whole dividend) and the quotient STORED was the
      *> truncated one (A1 +0.00E+00, A4 +3.30E-04); A2, A3 and A5 truncated the subsidiary quotient at 5 places
      *> (a remainder of 0.00001 where the rule gives 0.01, 1 and -0.01).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2923FESD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FE   PIC +9.99E+99.
       01 FE1  PIC +9.99E+9.
       01 HUGE PIC 9(25) VALUE 3000000000000000000000000.
       01 BIG  PIC 9(13) VALUE 5000000000000.
       01 R2   PIC 9V99.
       01 R5   PIC S9(5)V9(6) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 1 BY HUGE GIVING FE ROUNDED REMAINDER R2.
           DISPLAY "A1 [" FE "] [" R2 "]".
           DIVIDE 10 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A2 [" FE "] [" R5 "]".
           DIVIDE 1000 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A3 [" FE "] [" R5 "]".
           DIVIDE 1 BY 3000 GIVING FE REMAINDER R5.
           DISPLAY "A4 [" FE "] [" R5 "]".
           DIVIDE -10 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A5 [" FE "] [" R5 "]".
           DIVIDE 2 BY 3 GIVING FE ROUNDED REMAINDER R5.
           DISPLAY "A6 [" FE "] [" R5 "]".
           DIVIDE 3 INTO 10 GIVING FE REMAINDER R5.
           DISPLAY "A7 [" FE "] [" R5 "]".
           DIVIDE 0 BY 3 GIVING FE REMAINDER R5.
           DISPLAY "A8 [" FE "] [" R5 "]".
           MOVE 2 TO FE1.
           MOVE 7 TO R5.
           DIVIDE BIG BY 1 GIVING FE1 REMAINDER R5
               ON SIZE ERROR DISPLAY "A9 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "A9 WRONG - NO SIZE ERROR".
           DISPLAY "A9 [" FE1 "] [" R5 "]".
           GOBACK.
       END PROGRAM PB2923FESD.
*>--- test
*> id: pb2923_divide_remainder_float_usage
*> rules: [GR-14.9.12.4-5, GR-14.9.12.4-6, GR-14.9.12.4-7]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB2923 - DIVIDE ... GIVING identifier-3 REMAINDER identifier-4 WHEN IDENTIFIER-3 IS A BINARY
      *> FLOATING-POINT ITEM (FLOAT-LONG, FLOAT-SHORT). Native arithmetic.
      *>
      *> 14.9.12.4 6) b): "The quotient is then formed as specified in General rule 1 and stored in identifier-3 as
      *> specified in 14.7.7" - the REMAINDER phrase does not change what identifier-3 holds. 6) c): "a subsidiary
      *> quotient is developed that is signed and derived from the quotient by truncation of digits at the least
      *> significant end and that has the same number of digits and the same decimal point location as the data item
      *> referenced by identifier-3". A binary floating-point item has neither a digit count nor a fixed decimal point,
      *> only a format, so the subsidiary quotient is the quotient truncated (toward zero) into that format; 7): "the
      *> remainder is the result of multiplying the subsidiary quotient and the divisor and subtracting the product
      *> from the dividend". Before PB2923 the quotient was truncated at a FIXED scale of 0 (FLOAT-LONG, FLOAT-SHORT), so
      *> the whole quotient below 1 was lost (the remainder was the whole dividend) and the quotient STORED was an integer.
      *>
      *> The floating-point items are read through MOVE to a fixed-point item, which converts the item's exact value
      *> and truncates (14.6.8.2 and the documented conversion manner, docs/CONFORMANCE.md, kb/Work PB77), so the
      *> expectations do not depend on how DISPLAY writes a float.
      *> Worked by hand:
      *>   B1  1000 / 3: the binary64 nearest 333.33333... is 333.33333333333331438...; MOVEd to 9 places 333.333333333;
      *>       the remainder 1000 - 3 * 333.33333333333331438 = 5.7E-14 is 0.000000 at 6 places.
      *>   B2  1 / 3E24: 3.3333...E-25, a positive binary64 (its first six decimals past the 24th are 333333); the
      *>       remainder 1 - 3.33...E-25 * 3E24 is 1.1E-16 or less, 0.00 at 2 places (the old compiler left 1.00).
      *>   B3  2 / 3 into FLOAT-SHORT: without ROUNDED the quotient is truncated into the format (14.7.4.3 2), 10)):
      *>       11184810 * 2**-24 = 0.66666662693023681640625 (the binary32 nearest, 11184811 * 2**-24, lies ABOVE 2/3);
      *>       MOVEd to 9 places 0.666666626; remainder 2 - 3 * 0.66666662693023681640625 = 2**-23 =
      *>       0.00000011920928955078125.
      *>   B4  10 / 3 into FLOAT-SHORT: 13981013 * 2**-22 = 3.3333332538604736328125; MOVEd 3.333333253; remainder
      *>       10 - 3 * 3.3333332538604736328125 = 0.0000002384185791015625.
      *>   B5  -2 / 3: the same, negated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2923FL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL   USAGE FLOAT-LONG.
       01 FS   USAGE FLOAT-SHORT.
       01 HUGE PIC 9(25) VALUE 3000000000000000000000000.
       01 T9   PIC S9(3)V9(9).
       01 T30  PIC V9(30).
       01 R2   PIC 9V99.
       01 R5   PIC S9(5)V9(6).
       01 R30  PIC S9V9(30).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 1000 BY 3 GIVING FL REMAINDER R5.
           MOVE FL TO T9.
           DISPLAY "B1 [" T9 "] [" R5 "]".
           DIVIDE 1 BY HUGE GIVING FL REMAINDER R2.
           MOVE FL TO T30.
           DISPLAY "B2 [" T30 "] [" R2 "]".
           DIVIDE 2 BY 3 GIVING FS REMAINDER R30.
           MOVE FS TO T9.
           DISPLAY "B3 [" T9 "] [" R30 "]".
           DIVIDE 10 BY 3 GIVING FS REMAINDER R30.
           MOVE FS TO T9.
           DISPLAY "B4 [" T9 "] [" R30 "]".
           DIVIDE -2 BY 3 GIVING FS REMAINDER R30.
           MOVE FS TO T9.
           DISPLAY "B5 [" T9 "] [" R30 "]".
           GOBACK.
       END PROGRAM PB2923FL.
