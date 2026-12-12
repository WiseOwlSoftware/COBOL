*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1510_intermediate_rounding_nearest_even_tie
*> rules: [GR-11.9.11.2-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1510 (row GR-11.9.11.2-3) - NEAREST-EVEN, 11.9.11.2 GR3 c): "the intermediate data
      *>   item shall be rounded to the nearest value that can be represented exactly in SDIDI form.  If
      *>   two such values are equally near, the value in which the rightmost digit of the significand is
      *>   even shall be delivered."  Derivations (exact decimal arithmetic, Python decimal at precision
      *>   34, ROUND_HALF_EVEN over the exact value):
      *>   - 1 - 1.0E-50 rounds UP to 1 (the dropped digits are all 9s, far above half): -1 + 1 = 0.
      *>   - 1 - (5.0E-35 + 1.0E-60) is below the tie (digit 35 is 4): the nearest value is the 34 nines;
      *>     minus 1 is -1.0E-34, times 1.0E+34 is -1.  The defect read the dropped tail as excess and
      *>     answered +0.
      *>   - 1 - 5.0E-35 is the EXACT tie between 0.999...9 (34 nines, odd last digit) and 1.000...0 (even
      *>     last digit): the even neighbour is 1, so -1 + 1 = 0.
      *>   - (1 + 2.5E-33) is the exact tie between ...002 (even last digit) and ...003 (odd) at the 34th
      *>     digit: NEAREST-EVEN delivers ...002, so minus 1 is 2.0E-33 and times 1.0E+33 is 2 (NEAREST-AWAY
      *>     would deliver ...003 and 3 - the sibling program's TIE-EVEN-DIFFERS leg).
      *>   - (1.000000000000000000000000000000003 - 5.0000001E-34) lies BELOW the tie (the exact value is
      *>     1.0000000000000000000000000000000024999999): the nearest is ...002 in every NEAREST mode, so the
      *>     result is 2.  The subtracted operand is shifted down and its tail is NEGATIVE against a positive
      *>     sum - the sign case the defect got wrong (read as excess, it made the value a tie or above).
      *>   - 1234567890123456789012345678901 - 7.0E-30 (31 integer digits): the exact value
      *>     1234567890123456789012345678900.999999999999999999999999999993 has more than 34 digits and its
      *>     35th digit is a 9, so the nearest 34-digit value is 1234567890123456789012345678900.999 + one
      *>     unit = the integer 1234567890123456789012345678901 itself, which fits PIC S9(31).  Printed
      *>     with its sign.
      *>   cite.py --check 11.9.11.2 "the value in which the rightmost digit of the significand is even
      *>     shall be delivered" -> OK 11.9.11.2 3)  (printed rule 3) c)))
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1510NEV.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC S9 SIGN LEADING SEPARATE.
       01 W  PIC S9(31) SIGN LEADING SEPARATE.
       01 T  PIC S9 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = ((1 - 1.0E-50) - 1) * 1.0E+34
           DISPLAY "SUB-FAR=" R
           COMPUTE R = ((1 - (5.0E-35 + 1.0E-60)) - 1) * 1.0E+34
           DISPLAY "BELOW-TIE=" R
           COMPUTE R = ((1 - 5.0E-35) - 1) * 1.0E+34
           DISPLAY "TIE=" R
           COMPUTE T = ((1 + 2.5E-33) - 1) * 1.0E+33
           DISPLAY "TIE-EVEN-DIFFERS=" T
           COMPUTE T = ((1.000000000000000000000000000000003E+0
               - 5.0000001E-34) - 1) * 1.0E+33
           DISPLAY "BELOW-TIE-2=" T
           COMPUTE W = 1234567890123456789012345678901 - 7.0E-30
           DISPLAY "WIDE=" W
           GOBACK.
END PROGRAM PB1510NEV.
*>--- test
*> id: pb1510_intermediate_rounding_nearest_signed_tail
*> rules: [GR-11.9.11.2-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1510 (row GR-11.9.11.2-3) - the NEAREST modes of the same defect.  11.9.11.2 GR3 a)
      *>   (NEAREST-AWAY-FROM-ZERO, the default) and c) (NEAREST-EVEN): an intermediate that cannot be
      *>   represented exactly in SDIDI form (34 significant digits) is the NEAREST representable value.
      *>   Derivations (exact decimal arithmetic, Python decimal at precision 34, ROUND_HALF_UP over the
      *>   exact value; the NEAREST-EVEN column is the sibling program's):
      *>   - 1 - 1.0E-50 = 0.99999...9 whose 35th and later digits are all 9: the nearest 34-digit value
      *>     is 1 (rounded UP).  Minus 1 is 0, times 1.0E+34 is 0 - printed +0.
      *>   - 1.0E-50 - 1 mirrors it: -1, plus 1 is 0 - printed +0.
      *>   - 1 - (5.0E-35 + 1.0E-60): the exact value is 0.9999999999999999999999999999999999 followed by
      *>     4999...9 (digit 35 is a 4, BELOW the tie), so the nearest is the 34 nines = 1 - 1.0E-34 (NOT
      *>     1): minus 1 is -1.0E-34, times 1.0E+34 is -1.  The defect read the dropped tail as excess
      *>     and answered +0.
      *>   - 1 - 5.0E-35 is the exact tie (digit 35 is 5, nothing follows): NEAREST-AWAY goes to the value
      *>     farther from zero, 1 (11.9.11.2 3) b)).  -1 + 1 = 0 - printed +0.
      *>   The default mode is exercised here (no INTERMEDIATE ROUNDING phrase = NEAREST-AWAY-FROM-ZERO,
      *>   11.9.11.2 3) a)); the NEAREST-EVEN sibling is pb1510_intermediate_rounding_nearest_even_tie.
      *>   cite.py --check 11.9.11.2 "If the INTERMEDIATE ROUNDING clause is not specified, the
      *>     NEAREST-AWAY-FROM-ZERO phrase is implied" -> OK 11.9.11.2 3) a)
      *>   cite.py --check 11.9.11.2 "the value is rounded to the nearest value that can be
      *>     represented in that format" -> OK 11.9.11.2 3) b)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1510NAF.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9 SIGN LEADING SEPARATE.
       01 T PIC S9 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = ((1 - 1.0E-50) - 1) * 1.0E+34
           DISPLAY "SUB-FAR=" R
           COMPUTE R = ((1.0E-50 - 1) + 1) * 1.0E+34
           DISPLAY "ADD-FAR=" R
           COMPUTE R = ((1 - (5.0E-35 + 1.0E-60)) - 1) * 1.0E+34
           DISPLAY "BELOW-TIE=" R
           COMPUTE R = ((1 - 5.0E-35) - 1) * 1.0E+34
           DISPLAY "TIE=" R
      *> (1 + 2.5E-33) is the exact tie between ...002 and ...003 at the 34th digit: NEAREST-AWAY-
      *> FROM-ZERO delivers the one farther from zero, ...003 - minus 1 is 3.0E-33, times 1.0E+33 is 3
      *> (the NEAREST-EVEN sibling delivers ...002 and 2: the two modes are told apart here).
           COMPUTE T = ((1 + 2.5E-33) - 1) * 1.0E+33
           DISPLAY "TIE-AWAY-DIFFERS=" T
      *> (1.000000000000000000000000000000003 - 5.0000001E-34) is BELOW that tie (exact value
      *> 1.0000000000000000000000000000000024999999): the nearest is ...002, so the result is 2 -
      *> the opposite-sign tail the defect read as excess.
           COMPUTE T = ((1.000000000000000000000000000000003E+0
               - 5.0000001E-34) - 1) * 1.0E+33
           DISPLAY "BELOW-TIE-2=" T
           GOBACK.
END PROGRAM PB1510NAF.
*>--- test
*> id: pb1510_intermediate_rounding_truncation_signed_tail
*> rules: [GR-11.9.11.2-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1510 (row GR-11.9.11.2-3) - 11.9.11.2 GR3 e): "If the TRUNCATION phrase is specified
      *>   and an intermediate data item cannot be represented exactly in SDIDI form, the value shall be
      *>   the nearest value in that format that is nearer to zero than the intermediate value."
      *>   An SDIDI holds 34 significant digits.  Derivations (exact decimal arithmetic, checked with
      *>   Python decimal at precision 34 / ROUND_DOWN):
      *>   - 1 - 1.0E-50 is 0.99999...9 (fifty nines) - not
      *>     representable; the nearest 34-digit value nearer to zero is 0.9999999999999999999999999999999999
      *>     (thirty-four nines) = 1 - 1.0E-34.  Minus 1 that is -1.0E-34 exactly; times 1.0E+34 is -1.
      *>   - (1.0E-50 - 1) is -0.999...9 (34 nines, toward zero); plus 1 is +1.0E-34; times 1.0E+34 is +1.
      *>   - the control (the exponent gap fits the scratch): 1 - 1.0E-36 is 0.99999...9 (36 nines)
      *>     truncated to 34 nines; minus 1 is -1.0E-34, times 1.0E+34 is -1.
      *>   The defect folded the discarded tail of the opposite-signed operand into an UNSIGNED sticky bit
      *>   that the rounding read as excess in the result's direction, so the first two answered +0.
      *>   cite.py --check 11.9.11.2 "If the TRUNCATION phrase is specified and an intermediate data
      *>     item cannot be represented exactly in SDIDI form" -> OK 11.9.11.2 3)  (printed rule 3) e)))
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1510TRC.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = ((1 - 1.0E-50) - 1) * 1.0E+34
           DISPLAY "SUB-FAR=" R
           COMPUTE R = ((1.0E-50 - 1) + 1) * 1.0E+34
           DISPLAY "ADD-FAR=" R
           COMPUTE R = ((1 - 1.0E-36) - 1) * 1.0E+34
           DISPLAY "CONTROL=" R
           GOBACK.
END PROGRAM PB1510TRC.
