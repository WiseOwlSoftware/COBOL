*>--- conformance-case
*> id: l1_divide_quotient_remainder_standard_decimal
*> rules: [GR-14.9.12.4-1, GR-14.9.12.4-7, 2014-GR-8.8.1.5.2-p1,
*>    2014-GR-14.9.11.3-1, 2014-GR-14.9.11.3-7, 2014-FMT-14.9.11.1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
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
      *> DERIVED VALUES. Lines A to E are identical to the native twin, lines F to H are not. §2023:8.8.1.5's intermediate
      *> carries 34 significant digits, so for the operands of A to E the standard-mode expression value and the
      *> native quotient agree to far beyond the receivers' precision, and §2023:14.7.7 GR3 then applies the
      *> SAME truncation or ROUNDED transfer:
      *>   A=3.333  10 / 3 truncated at three fraction digits.
      *>   B=13     100 / 8 = 12.5, ROUNDED nearest-away-from-zero.
      *>   C= 14   2   quotient 14, remainder 100 − 14 × 7 = 2.
      *>   D=3.33 0.01  quotient 3.33, remainder 10 − 3.33 × 3 = 0.01.
      *>   E=6.7 0.20  stored quotient ROUNDED to 6.7; subsidiary quotient TRUNCATED to 6.6 (GR6c);
      *>               remainder 20 − 6.6 × 3 = 0.20.
      *>   F, G, H (formats 1, 2 and 3): 1 / 1.000000000000001, and 1.0E+15 / (1.0E+15 + 1), is
      *>               1 - 1.0E-15 + 1.0E-30 - 1.0E-45 + ..., that is 0.999999999999999000000000000000999999999999999...
      *>               Rounded to 34 digits (§2023:8.8.1.5.2, §2023:11.9.11.2 GR3 a), §2014:8.8.1.5.1, §2014:11.9.9.2
      *>               GR4 a)) it is 0.999999999999999000000000000001; the exact quotient cut to 30 decimal places, as
      *>               native arithmetic may give it, ends in 0. Fails if the ARITHMETIC clause is not applied to
      *>               the DIVIDE statement of any of the three formats.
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
       01 W-QA PIC 9.999.
       01 W-QB PIC Z9.
       01 W-QC PIC ZZ9.
       01 W-RC PIC ZZ9.
       01 W-QD PIC 9.99.
       01 W-RD PIC 9.99.
       01 W-QE PIC 9.9.
       01 W-RE PIC 9.99.
       01 W-F  PIC 9V9(30) VALUE 1.
       01 W-FD PIC 9V9(15) VALUE 1.000000000000001.
       01 W-A  PIC 9(16) VALUE 1000000000000000.
       01 W-B  PIC 9(16) VALUE 1000000000000001.
       01 W-G  PIC 9.9(30).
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
           DIVIDE W-FD INTO W-F
           MOVE W-F TO W-G
           DISPLAY "F=" W-G
           DIVIDE W-B INTO W-A GIVING W-G
           DISPLAY "G=" W-G
           MOVE 0 TO W-G
           DIVIDE W-A BY W-B GIVING W-G
           DISPLAY "H=" W-G
           STOP RUN.
