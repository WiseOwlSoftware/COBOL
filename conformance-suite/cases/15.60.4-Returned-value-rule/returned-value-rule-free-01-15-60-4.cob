*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3860_mean_rounded_mode_below_2014
*> rules: [RV-15.60.4-1]
*> portable: unverified
*>---
      *> kb/Work PB3860 - THE EDITION EDGE of the 2014 positive
      *> conformance-suite/cases/15.60.4-Returned-value-rule/pb3860_mean_one_value.
      *> That positive tells MEAN's one value from its cut with the ROUNDED MODE IS phrase, a COBOL-2014 introduction
      *> (14.7.4.2): at --std 2002 a bare ROUNDED is all a receiving statement can write, so the phrase alone is refused,
      *> COBOL0803, and the program below is refused at 2002 whatever FUNCTION MEAN returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3860MEANNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2  PIC S9V99.
       01 A   PIC S9V9(8) VALUE 0.00000001.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R2 ROUNDED MODE IS AWAY-FROM-ZERO = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           STOP RUN.
*>--- test
*> id: pb3954_exact_quotient_places_below_2014
*> rules: [RV-15.60.4-1]
*> portable: unverified
*>---
      *> kb/Work PB3954 - THE EDITION EDGE of the 2014 positive
      *> conformance-suite/cases/15.60.4-Returned-value-rule/pb3954_exact_quotient_places.
      *> That positive carries a leg under the ROUNDED MODE IS phrase, a COBOL-2014 introduction (14.7.4.2): at --std 2002 a
      *> bare ROUNDED is all a receiving statement can write, so the phrase alone is refused, COBOL0803, and the program
      *> below is refused at 2002 whatever FUNCTION MEAN returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3954QUONEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2  PIC S9(3)V9(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R2 ROUNDED MODE IS TRUNCATION = FUNCTION MEAN(1 2 3) / 3 * 3.
           STOP RUN.
*>--- test
*> id: pb3860_mean_one_value
*> rules: [RV-15.60.4-1, GR-14.7.4.3-2, GR-14.7.4.3-3, GR-14.7.4.3-4, GR-14.7.4.3-5, GR-14.7.4.3-6, GR-14.7.4.3-8, GR-14.7.4.3-9, GR-14.7.4.3-10]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> PB3860 - FUNCTION MEAN HAS ONE VALUE, WHATEVER RECEIVES IT. 15.60.1: "The MEAN function returns a numeric value that
      *> is the arithmetic mean (average) of its arguments." 15.60.4 r1c gives the equivalent arithmetic expression
      *> ((argument-11 + argument-12 + ... + argument-1n) / n), and under native arithmetic 15.4.1 grants "an
      *> implementor-defined approximation of the value of that expression". WiseOwl COBOL's determination (owner,
      *> 2026-10-26: one reference, one value) is the standard-mode value, the SDIDI quotient, in every mode and for
      *> every receiver. The receiving statement then rounds that one value ONCE, by the ROUNDED phrase it wrote
      *> (14.7.4.3 r3 AWAY-FROM-ZERO, r4 NEAREST-AWAY-FROM-ZERO, r5 NEAREST-EVEN, r6 NEAREST-TOWARD-ZERO, r8
      *> TOWARD-GREATER, r9 TOWARD-LESSER, r10 TRUNCATION) and by TRUNCATION when it wrote none (r2). Before PB3860 the native
      *> quotient was first cut at max(receiver scale, sum scale + 1, 6) places and the receiver's mode then rounded the
      *> cut, so MEAN of 0.00000001 and nineteen zeros (5E-10) stored 0.00 under ROUNDED MODE AWAY-FROM-ZERO into a PIC
      *> S9V99 where the one rounding of 5E-10 is 0.01, and 0.000000000 under NEAREST-AWAY-FROM-ZERO into a PIC S9V9(9)
      *> where the tie rounds away, 0.000000001.
      *> A: the mean 5E-10 (sum 1E-8, n = 20) into receivers of 2, 9, 10 and 12 places under every mode that tells the exact
      *>    value from its cut: AWAY-FROM-ZERO 0.01 (2 places), 0.0000000005 (10), 0.000000001 (9); TOWARD-GREATER 0.01;
      *>    TOWARD-LESSER 0.00; the exact tie at 9 places (5E-10 is half of 1E-9): NEAREST-EVEN 0.000000000 (the even
      *>    neighbour), NEAREST-AWAY-FROM-ZERO 0.000000001, NEAREST-TOWARD-ZERO 0.000000000; no ROUNDED truncates to 0.
      *> B: the negative mean -5E-10: TOWARD-LESSER 0.01 and the NEAREST-AWAY-FROM-ZERO tie -0.000000001.
      *> C: sum scale 6, n = 20, mean 5E-8: the cut working scale (7) was below the mean's own 8 places, so AWAY-FROM-ZERO
      *>    into 2 places stored 0.00 where 0.01 is owed; the unrounded store into 9 places keeps 0.000000050.
      *> D: the inexact quotient 5/3 of MEAN(1 2 2) rounds once at the receiver: 1.67 AWAY-FROM-ZERO, 1.66 TOWARD-LESSER
      *>    and unrounded, and 1.666666667 TOWARD-GREATER at 9 places.
      *> E: the function inside an arithmetic expression (* 1) keeps its one value: 0.000000001 NEAREST-AWAY-FROM-ZERO.
      *> F: the relation condition against the exact 5E-10 holds (EQ) and the function exceeds zero (GT).
      *> G: a table(ALL) argument (twenty elements, one of them 1E-8) is the same mean: 0.01 and 0.000000001.
      *> cite.py --check 15.60.1 "arithmetic mean (average) of its arguments" -> OK 15.60.1
      *> cite.py --check 15.60.4 "The equivalent arithmetic expression is as follows" -> OK 15.60.4 1)
      *> cite.py --check 15.4.1 "an implementor-defined approximation of the value of that expression" -> OK 15.4.1
      *> cite.py --check 14.7.4.3 "ROUNDED MODE IS TRUNCATION had been specified" -> OK 14.7.4.3 2)
      *> cite.py --check 14.7.4.3 "rounded to the nearest value farther from zero" -> OK 14.7.4.3 3)
      *> cite.py --check 14.7.4.3 "If two such values are equally near, the value farther from zero is chosen" -> OK 14.7.4.3 4)
      *> cite.py --check 14.7.4.3 "the value whose rightmost digit is even is chosen" -> OK 14.7.4.3 5)
      *> cite.py --check 14.7.4.3 "the value nearest to zero is chosen" -> OK 14.7.4.3 6)
      *> cite.py --check 14.7.4.3 "rounded to the nearest larger value" -> OK 14.7.4.3 8)
      *> cite.py --check 14.7.4.3 "rounded to the nearest smaller value" -> OK 14.7.4.3 9)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3860MEAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2   PIC S9V99      SIGN LEADING SEPARATE.
       01 R9   PIC S9V9(9)    SIGN LEADING SEPARATE.
       01 R10  PIC S9V9(10)   SIGN LEADING SEPARATE.
       01 R12  PIC S9V9(12)   SIGN LEADING SEPARATE.
       01 A    PIC S9V9(8)    VALUE 0.00000001.
       01 NA   PIC S9V9(8)    VALUE -0.00000001.
       01 B    PIC S9V9(6)    VALUE 0.000001.
       01 ONE  PIC 9          VALUE 1.
       01 TWO  PIC 9          VALUE 2.
       01 TBL.
          05 TE PIC S9V9(8)   OCCURS 20.
       PROCEDURE DIVISION.
           COMPUTE R12 = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A1=" R12.
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A2=" R2.
           COMPUTE R10 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A3=" R10.
           COMPUTE R9 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A4=" R9.
           COMPUTE R9 = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A5=" R9.
           COMPUTE R2 ROUNDED MODE TOWARD-GREATER = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A6=" R2.
           COMPUTE R2 ROUNDED MODE TOWARD-LESSER = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A7=" R2.
           COMPUTE R9 ROUNDED MODE NEAREST-EVEN = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A8=" R9.
           COMPUTE R9 ROUNDED MODE NEAREST-AWAY-FROM-ZERO = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A9=" R9.
           COMPUTE R9 ROUNDED MODE NEAREST-TOWARD-ZERO = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "A10=" R9.
           COMPUTE R2 ROUNDED MODE TOWARD-LESSER = FUNCTION MEAN(NA 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "B1=" R2.
           COMPUTE R9 ROUNDED MODE NEAREST-AWAY-FROM-ZERO = FUNCTION MEAN(NA 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "B2=" R9.
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MEAN(B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "C1=" R2.
           COMPUTE R9 = FUNCTION MEAN(B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0).
           DISPLAY "C2=" R9.
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MEAN(ONE TWO TWO).
           DISPLAY "D1=" R2.
           COMPUTE R2 ROUNDED MODE TOWARD-LESSER = FUNCTION MEAN(ONE TWO TWO).
           DISPLAY "D2=" R2.
           COMPUTE R2 = FUNCTION MEAN(ONE TWO TWO).
           DISPLAY "D3=" R2.
           COMPUTE R9 ROUNDED MODE TOWARD-GREATER = FUNCTION MEAN(ONE TWO TWO).
           DISPLAY "D4=" R9.
           COMPUTE R9 ROUNDED MODE NEAREST-AWAY-FROM-ZERO = FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0) * 1.
           DISPLAY "E1=" R9.
           IF FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0) = 0.0000000005
               DISPLAY "F1=EQ"
           ELSE
               DISPLAY "F1=NE"
           END-IF.
           IF FUNCTION MEAN(A 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0) > 0
               DISPLAY "F2=GT"
           ELSE
               DISPLAY "F2=LE"
           END-IF.
           MOVE ZERO TO TBL.
           MOVE 0.00000001 TO TE(1).
           COMPUTE R2 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION MEAN(TE(ALL)).
           DISPLAY "G1=" R2.
           COMPUTE R9 ROUNDED MODE NEAREST-AWAY-FROM-ZERO = FUNCTION MEAN(TE(ALL)).
           DISPLAY "G2=" R9.
           GOBACK.
       END PROGRAM PB3860MEAN.
*>--- test
*> id: arith_standard
*> rules: [RV-15.60.4-1, GR-8.8.1.2-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 11.9.5 / 8.8.1.5 - ARITHMETIC IS STANDARD (the 2002 mode; Annex E.2 item 21) evaluates every
      *> arithmetic operation in the standard-decimal intermediate (SDIDI - 34 significant digits, one
      *> rounding per operation under INTERMEDIATE ROUNDING, default NEAREST-AWAY-FROM-ZERO 11.9.11 r3a).
      *> HAND-DERIVED expectations (P10 Step 12):
      *> W1: 2/7 -> 0.2857142857142857142857142857142857 (34 digits; 35th digit 1 rounds down); *7 ->
      *>     1|9999...9 (35 digits) -> round digit 9 rounds UP -> exactly 2 -> W1=2.00000. Native clips the
      *>     quotient toward the receiver scale first -> 1.99997 (the pinned divergence witness).
      *> W2: 1.000000001 ** 2 per 8.8.1.5.4 r2b = (b * b) exactly = 1.000000002000000001 (19 sig digits
      *>     < 34 -> NO rounding). Native computes ** in IEEE double (16-17 digits) and loses the last digit.
      *> W3: 9999999999 ** 3 per r2c = ((b*b)*b): b*b = 99999999980000000001 (20 digits, exact);
      *>     *b = 10^30 - 3*10^20 + 3*10^10 - 1 = 999999999700000000029999999999 (30 digits, exact).
      *> W4: (10 ** 3200) * (10 ** 3000): each power is exact in SDIDI (adjusted exponents 3200/3000);
      *>     the product's adjusted exponent 6200 exceeds decimal128's +6144 -> EC-SIZE-OVERFLOW
      *>     (8.8.1.5.2 r2) -> the size error condition -> ON SIZE ERROR; W4 stays 00000 (14.7.5).
      *> W5: a COMP-2 operand (this implementation's float-long) keeps NATIVE arithmetic in force for its
      *>     operation even under ARITHMETIC IS STANDARD: §2002:8.8.1.3 "When a data item described with a
      *>     usage of binary-char, binary-short, binary-long, binary-double, float-short, float-long, or
      *>     float-extended is an" operand ... "the techniques used shall be those specified for native
      *>     arithmetic" (kb/Work PB5648). Native IEEE binary64 computes 0.1d * 3 = 0.30000000000000004440892...,
      *>     whose scale-18 store (truncated, 14.7.4.3 r2) is 0.300000000000000044. The SDIDI evaluation would
      *>     give 0.300000000000000016, so the line witnesses which mode the float operand puts in force.
      *> MEAN: 15.4.1 r1 + NOTE 2 - under standard arithmetic FUNCTION MEAN(a b c) = (a + b + c) / 3 is a
      *>     TRUE relation (both sides are the SAME SDIDI division 4/3); under native the function's
      *>     working-scale quotient differs from the expression's guard-scale quotient.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARSTP10AS.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC 9V9(5).
       01 W2 PIC 9V9(18).
       01 W3 PIC 9(30).
       01 W4 PIC 9(5) VALUE 0.
       01 W5 PIC 9V9(18).
       01 FL USAGE COMP-2 VALUE 0.1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "ARSTOK".
           COMPUTE W1 = 2 / 7 * 7.
           DISPLAY "W1=" W1.
           COMPUTE W2 = 1.000000001 ** 2.
           DISPLAY "W2=" W2.
           COMPUTE W3 = 9999999999 ** 3.
           DISPLAY "W3=" W3.
           COMPUTE W4 = (10 ** 3200) * (10 ** 3000)
               ON SIZE ERROR DISPLAY "RANGE-EC"
           END-COMPUTE.
           DISPLAY "W4=" W4.
           COMPUTE W5 = FL * 3.
           DISPLAY "W5=" W5.
           IF FUNCTION MEAN(1 1 2) = (1 + 1 + 2) / 3
               DISPLAY "MEAN-EAE-OK"
           ELSE
               DISPLAY "MEAN-EAE-DIFFERS"
           END-IF.
           GOBACK.
END PROGRAM ARSTP10AS.
*>--- test
*> id: pb3954_exact_quotient_places
*> rules: [RV-15.60.4-1, RV-15.84.4-2]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3954 - AN EXACT QUOTIENT OR ROOT IS HELD AT THE PLACES THE VALUE HAS, NOT PADDED TO 34 DIGITS.
      *> 8.8.1.5.3: "Addition, subtraction, multiplication and division are performed as specified in ISO/IEC 60559:2020,
      *> 5.4.1", whose exact result takes the representation nearest the PREFERRED exponent (the dividend's less the
      *> divisor's; for the square root half the operand's, rounded down) and only an INEXACT result fills the 34 digits
      *> of the standard-decimal intermediate data item. 15.84.4 r2 gives SQRT the same definition. The compiler's
      *> division pre-scaled every quotient to 34-36 digits, so an EXACT one such as (1 + 2 + 3) / 3 was held as
      *> 2.000...0 at 33 places, and everything that reads the places a value is held at read 33 where the value has 0.
      *> The native quotient is the one such reader: the working scale of a quotient NESTED over an operand follows the
      *> operand's places (docs/NUMERIC_DESIGN.md, the written precision), so `FUNCTION MEAN (1 2 3) / 3 * 3` truncated its
      *> inner quotient at a finer scale than the literal spelling of the same value, `2 / 3 * 3`, and stored 2.00000000
      *> where the literal stores 1.99999999.
      *> WiseOwl COBOL's determination (owner: one reference, one value; PB3860) is that a function's returned value acts as
      *> the number it is, wherever it came from: MEAN of (1 2 3) IS 2, MEAN of (1 2) IS 1.5, MEAN of (1 1 4) IS 2. Every
      *> leg therefore compares the function spelling against its literal control and must find them equal (SAME), and
      *> prints both stores. The controls pin the numbers: the nested native quotient truncates at the working scale
      *> (PB3538), so 2 / 3 * 3 is 1.99999999 into 8 places and 1.5 / 7 * 7 is 1.49999999.
      *> A: MEAN (1 2 3) / 3 * 3 against 2 / 3 * 3.   B: MEAN (1 2) / 7 * 7 against 1.5 / 7 * 7.
      *> C: MEAN (1 1 4) / 3 * 3 against 2 / 3 * 3.   D: the chain MEAN (1 2 3) / K / K / K / K against 2 / K / K / K / K.
      *> E: the same A under ROUNDED MODE IS TRUNCATION, the COBOL-2014 phrase that gives this program its edition (14.7.4.2).
      *> cite.py --check 8.8.1.5.3 "performed as specified in ISO/IEC 60559:2020" -> OK 8.8.1.5.3
      *> cite.py --check 15.84.4 "rounded to 34 digits according to the rules for standard-decimal arithmetic" -> OK 15.84.4 2)
      *> cite.py --check 14.7.4.3 "ROUNDED MODE IS TRUNCATION had been specified" -> OK 14.7.4.3 2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3954QUO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FNV   PIC S9(3)V9(8) SIGN LEADING SEPARATE.
       01 LITV   PIC S9(3)V9(8) SIGN LEADING SEPARATE.
       01 K    PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE FNV = FUNCTION MEAN(1 2 3) / 3 * 3.
           COMPUTE LITV = 2 / 3 * 3.
           PERFORM SHOW-A.
           COMPUTE FNV = FUNCTION MEAN(1 2) / 7 * 7.
           COMPUTE LITV = 1.5 / 7 * 7.
           PERFORM SHOW-B.
           COMPUTE FNV = FUNCTION MEAN(1 1 4) / 3 * 3.
           COMPUTE LITV = 2 / 3 * 3.
           PERFORM SHOW-C.
           COMPUTE FNV = FUNCTION MEAN(1 2 3) / K / K / K / K.
           COMPUTE LITV = 2 / K / K / K / K.
           PERFORM SHOW-D.
           COMPUTE FNV ROUNDED MODE IS TRUNCATION = FUNCTION MEAN(1 2 3) / 3 * 3.
           COMPUTE LITV ROUNDED MODE IS TRUNCATION = 2 / 3 * 3.
           PERFORM SHOW-E.
           GOBACK.
       SHOW-A.
           DISPLAY "A F=" FNV " L=" LITV WITH NO ADVANCING.
           IF FNV = LITV DISPLAY " SAME" ELSE DISPLAY " DIFFER" END-IF.
       SHOW-B.
           DISPLAY "B F=" FNV " L=" LITV WITH NO ADVANCING.
           IF FNV = LITV DISPLAY " SAME" ELSE DISPLAY " DIFFER" END-IF.
       SHOW-C.
           DISPLAY "C F=" FNV " L=" LITV WITH NO ADVANCING.
           IF FNV = LITV DISPLAY " SAME" ELSE DISPLAY " DIFFER" END-IF.
       SHOW-D.
           DISPLAY "D F=" FNV " L=" LITV WITH NO ADVANCING.
           IF FNV = LITV DISPLAY " SAME" ELSE DISPLAY " DIFFER" END-IF.
       SHOW-E.
           DISPLAY "E F=" FNV " L=" LITV WITH NO ADVANCING.
           IF FNV = LITV DISPLAY " SAME" ELSE DISPLAY " DIFFER" END-IF.
END PROGRAM PB3954QUO.
