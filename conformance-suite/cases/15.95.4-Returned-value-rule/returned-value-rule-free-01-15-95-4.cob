*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb121_test_numval_f_capacity
*> rules: [RV-15.95.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB121 — TEST-NUMVAL-F's ISO 15.95.4 r1 b) 6 capacity leg: "If standard-decimal arithmetic ...
      *> is in effect, and the magnitude of the numeric value in the argument exceeds the capacity of the
      *> standard intermediate data item used for that mode of arithmetic, the returned value is the position
      *> of the first digit of the exponent." The SDIDI range is +/-9.999...E+6144 (ISO 8.8.1.5.2 NOTE 2) and
      *> four exponent digits reach past it. Hand-derived: "1E+9999" -> the first exponent digit is position 4;
      *> "123E+6143" has most-significant-digit exponent 2+6143 = 6145 -> its first exponent digit is position
      *> 6; "1E+6144" and "-9.9E+6144" sit exactly at the cap and CONFORM; "1E-9999" is underflow, which does
      *> not "exceed the capacity" (the NUMVAL-F value twin's own 8.8.1.5.2 range check disposes of it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB121CP.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+9999")
           IF R = 4 DISPLAY "OVER OK" ELSE DISPLAY "OVER BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("123E+6143")
           IF R = 6 DISPLAY "MSD OK" ELSE DISPLAY "MSD BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+6144")
           IF R = 0 DISPLAY "EDGE OK" ELSE DISPLAY "EDGE BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("-9.9E+6144")
           IF R = 0 DISPLAY "NEG OK" ELSE DISPLAY "NEG BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E-9999")
           IF R = 0 DISPLAY "UNDR OK" ELSE DISPLAY "UNDR BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("--1")
           IF R = 2 DISPLAY "SIGN OK" ELSE DISPLAY "SIGN BAD " R END-IF
           GOBACK.
END PROGRAM PB121CP.
*>--- test
*> id: pb121_test_numval_f_positions
*> rules: [RV-15.95.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB121 — TEST-NUMVAL-F's ISO 15.95.4 r1 b)/c) dispatch under NATIVE arithmetic. Leg b: "if one
      *> or more characters are in error, the position of the first character in error" — a scan that broke on
      *> a real character reports THAT character even when no significand digit was scanned ("--1" -> 2: the
      *> second sign; "ABC" -> 1). Leg c ("Otherwise" - LENGTH+1) covers only no-character-in-error shapes; the
      *> defect returned LENGTH+1 for both. And r1 b) 6's capacity leg names ONLY the standard arithmetic
      *> modes, so under native arithmetic "1E+999" CONFORMS (0) — pinning the mode gate from the native side.
      *> The test runs at 2002, where the exponent has "one, two, or three digits" (§2002:15.56.2 AR1) and "the
      *> character in error for the exponent of an argument that is greater than 3 digits is the position of the
      *> 4th digit of the exponent" (§2002:15.77.3 RV1 NOTE 2), so "1E+9999" is 7 (kb/Work PB5719).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB121NP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F("--1")
           IF R = 2 DISPLAY "SIGN OK" ELSE DISPLAY "SIGN BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("ABC")
           IF R = 1 DISPLAY "ALPH OK" ELSE DISPLAY "ALPH BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("+.A")
           IF R = 3 DISPLAY "INCH OK" ELSE DISPLAY "INCH BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(" +.")
           IF R = 4 DISPLAY "INCO OK" ELSE DISPLAY "INCO BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+999")
           IF R = 0 DISPLAY "NCAP OK" ELSE DISPLAY "NCAP BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+9999")
           IF R = 7 DISPLAY "NEXP OK" ELSE DISPLAY "NEXP BAD " R END-IF
           GOBACK.
END PROGRAM PB121NP.
*>--- test
*> id: pb256-standard-binary-test-numval-f
*> rules: [RV-15.95.4-1]
*> portable: unverified
*>---
      *> kb/Work PB256 — the TEST-NUMVAL-F twin of standard-binary-test-numval-2014.
      *> §2023:15.95.4 RV1b) 3 ("If standard-binary arithmetic is in effect, the argument contains a
      *> significand longer than 35 digits …"), b) 5 and b) 6 each name STANDARD-BINARY beside
      *> STANDARD-DECIMAL, and §2023:15.69.3 AR3's first sentence bounds that mode's significand at 35.
      *> ARITHMETIC IS STANDARD-BINARY is DECLINED (owner decision D-A, protocol 2026-08-30,
      *> kb/Work PB198): Annex A.3 item 2 makes the clause processor-dependent and ISO §2023:4.2.6 gives
      *> the implementor the discretion not to claim support, plus the duty to warn at compile time
      *> and to document the absence (docs/CONFORMANCE.md §1/§2). So those half-rules are UNREACHABLE
      *> rather than unwritten — and, exactly as its TEST-NUMVAL sibling says, the decline is proven
      *> here ON THE PATH the §2023:15.95 rows are about rather than on the OPTIONS clause in isolation.
      *> The 35 itself is recorded in ArithmeticModes.NumvalDigitCap so the table has no hole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBTNVF2014.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4)V9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1.5E+3").
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: pb256_test_numval_f_spaces
*> rules: [RV-15.95.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB256 — ⛔ THE DETERMINATION THAT USED TO BE MADE IN SILENCE: a space does NOT split the
      *> exponent's `n`. Two ISO sentences pull in opposite directions and they give DIFFERENT answers, so
      *> this fixture exists to pin the one WiseOwl COBOL took (docs/CONFORMANCE.md §3).
      *>
      *> ⛔ THE RULES ARE THE NUMVAL-F FUNCTION'S. §2023:15.95.1 says TEST-NUMVAL-F "verifies that the contents of
      *> argument-1 conform to the specification for argument-1 of the NUMVAL-F function", and §2023:15.95.4 RV1a
      *> imports §2023:15.69.3 whole, so every citation below is to the NUMVAL-F clause and reaches this function
      *> through that import.
      *>
      *> §2023:15.69.3 AR5 (NUMVAL-F argument rules) — "Leading and trailing spaces in argument-1 are ignored. Embedded spaces in
      *> argument-1 are ignored EXCEPT between the first numeric digit and the last digit that precedes a
      *> letter 'E'" (cite.py --check 15.69.3 -> OK, rule 5). Its except-clause names only the SIGNIFICAND.
      *> Read as "elide the space and JOIN the runs on either side", an exponent written with an interior
      *> space would be one number: "1E+1 234" would have the four-digit exponent 1234 and CONFORM (0), and
      *> "1E+1 2345" would have the five-digit exponent 12345, whose fifth digit §2023:15.95.4 RV1b 5 puts at
      *> position 9. WiseOwl COBOL answers 0 to NEITHER and 9 to neither — see EIN4/EIN5 below.
      *>
      *> THE OTHER READING WINS, on two independent grounds:
      *>  (a) §2023:15.69.3 AR1's format figure — verified on the PRINTED page 898, not only in the transcription
      *>      — draws `n` as ONE contiguous metavariable ("n is one, two, three, or four digits representing
      *>      the exponent"; cite.py --check 15.69.3 -> OK, rule 1) with [ space-string ] only BEFORE and
      *>      AFTER it. So the space in "1E+1 2345" is the legal TRAILING space-string and the '2' after it
      *>      is simply outside the format.
      *>  (b) §2023:15.95.4 RV1b 1 governs the case directly and is UNQUALIFIED as to which digit run: "if one
      *>      or more spaces are embedded within a string of numeric characters, the returned value is the
      *>      position of the first non-space character following the spaces" (cite.py --check 15.95.4 ->
      *>      OK, 1) b) 1.) — while sub-notes 2, 3 and 4 of that same list each say "of the significand"
      *>      explicitly. The drafters distinguished inside one list, so sub-note 1 reaches the exponent.
      *> "ignored" therefore means the space CONTRIBUTES NOTHING where the figure admits one, never that the
      *> runs on either side join.
      *>
      *> Hand-derived, under NATIVE arithmetic at --std 2023 (§2023:15.95.4 RV1b) 5's own precondition names the
      *> standard modes; under native the same positions fall out of leg b) generic, because r1's where-
      *> clause caps `n` at four digits with no arithmetic-mode qualification — the standard-decimal side is
      *> conformance:cases/15.93.4-Returned-value-rule/pb256_test_numval_standard_decimal):
      *>   EIN4  "1E+1 234"    -> 6   the '2' at position 6 (⛔ 0 under the joined reading)
      *>   EIN5  "1E+1 2345"   -> 6   the '2' at position 6 (⛔ 9 under the joined reading)
      *>   ESIG  "1E + 1 2"    -> 8   the same, with the figure's other two space slots occupied
      *>   EFIVE "1E+12345"    -> 8   CONTIGUOUS five-digit exponent: r1 b) 5's own shape, fifth digit at 8
      *>   EBEF  "1E+ 1234"    -> 0   the figure's [ space-string ] BETWEEN the exponent sign and n
      *>   EAFT  "1E+1234 "    -> 0   the figure's TRAILING [ space-string ] after n
      *>   SIG1  "0 1E+2"      -> 3   §2023:15.95.4 RV1b 1's VERBATIM example (the significand's own space)
      *>   SIG2  "1 2E+3"      -> 3   the same rule one position along
      *>   ALLSP " + 1.5E + 1 " -> 0  every space in a figure-licensed slot
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB256FSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+1 234")
           IF R = 6 DISPLAY "EIN4 OK" ELSE DISPLAY "EIN4 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+1 2345")
           IF R = 6 DISPLAY "EIN5 OK" ELSE DISPLAY "EIN5 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E + 1 2")
           IF R = 8 DISPLAY "ESIG OK" ELSE DISPLAY "ESIG BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+12345")
           IF R = 8 DISPLAY "EFIVE OK" ELSE DISPLAY "EFIVE BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+ 1234")
           IF R = 0 DISPLAY "EBEF OK" ELSE DISPLAY "EBEF BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+1234 ")
           IF R = 0 DISPLAY "EAFT OK" ELSE DISPLAY "EAFT BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("0 1E+2")
           IF R = 3 DISPLAY "SIG1 OK" ELSE DISPLAY "SIG1 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1 2E+3")
           IF R = 3 DISPLAY "SIG2 OK" ELSE DISPLAY "SIG2 BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(" + 1.5E + 1 ")
           IF R = 0 DISPLAY "ALLSP OK" ELSE DISPLAY "ALLSP BAD " R END-IF
           GOBACK.
       END PROGRAM PB256FSP.
*>--- test
*> id: pb4096_test_numval_f_exponent_char_in_error
*> rules: [RV-15.95.4-1, AR-15.69.3-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4096 - ISO 15.95.4 r1 b): "Otherwise, if one or more characters are in error, the position of
      *> the first character in error"; r1 c) (LENGTH + 1) is only the "Otherwise" of no character in error. The
      *> exponent of a NUMVAL-F argument is `E [space-string] {+|-} [space-string] n` with n "one, two, three, or
      *> four digits" (15.69.3 r1), so after `E+` a character that is neither a digit nor a space is a character in
      *> error and TEST-NUMVAL-F names ITS position; only text that ENDS after the sign is valid-but-incomplete
      *> (LENGTH + 1). The defect returned LENGTH + 1 for both (10 for "12.34E+AB", 6 for "1E++2").
      *> Hand-derived positions (1-based):
      *>   "12.34E+AB"  1 2 . 3 4 E + A B           -> 8  the A, the first character after the sign
      *>   "1E++2"      1 E + + 2                   -> 4  the second +
      *>   "1E-X"       1 E - X                     -> 4  the X
      *>   "1E+ A"      1 E + space A               -> 5  the space-string after the sign is legal, A is not
      *>   "1E+1A"      1 E + 1 A                   -> 5  one exponent digit, then a trailing character in error
      *>   "1E+"        1 E +                       -> 4  ends after the sign: r1 c, LENGTH + 1
      *>   "1E+ "       1 E + space                 -> 5  the same with the legal trailing space-string
      *>   "1E+12"      conforming                  -> 0
      *> Each is tested through a literal argument AND a data item, since a literal argument may be folded at
      *> compile time and a data item reaches the runtime scan.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4096EXPCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(9)  VALUE "12.34E+AB".
       01 A2 PIC X(5)  VALUE "1E++2".
       01 A3 PIC X(4)  VALUE "1E-X".
       01 A4 PIC X(5)  VALUE "1E+ A".
       01 A5 PIC X(5)  VALUE "1E+1A".
       01 A6 PIC X(3)  VALUE "1E+".
       01 A7 PIC X(4)  VALUE "1E+ ".
       01 A8 PIC X(5)  VALUE "1E+12".
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F("12.34E+AB")
           DISPLAY "L1=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A1)
           DISPLAY "D1=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E++2")
           DISPLAY "L2=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A2)
           DISPLAY "D2=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E-X")
           DISPLAY "L3=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A3)
           DISPLAY "D3=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+ A")
           DISPLAY "L4=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A4)
           DISPLAY "D4=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+1A")
           DISPLAY "L5=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A5)
           DISPLAY "D5=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+")
           DISPLAY "L6=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A6)
           DISPLAY "D6=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+ ")
           DISPLAY "L7=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A7)
           DISPLAY "D7=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1E+12")
           DISPLAY "L8=" R
           COMPUTE R = FUNCTION TEST-NUMVAL-F(A8)
           DISPLAY "D8=" R
           GOBACK.
       END PROGRAM PB4096EXPCH.
