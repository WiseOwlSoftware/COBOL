*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb13_float_quantize_siblings
*> rules: [RV-15.69.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB13 (siblings) - the float->fixed quantizer's three OTHER faces. The headroom golden
      *> pb13_float_quantize_headroom pins the two cases the fix-queue entry carried; this one pins the cases the
      *> SWEEP for that entry's siblings found (CLAUDE.md rule 4 - every bug is a pattern), each of which was
      *> silently wrong on the same mechanism and none of which the entry named.
      *>
      *> THE MECHANISM, once: CobolIntrinsics#FromDouble lands a double at a WORKING scale and saturates at
      *> Int128.MaxValue. The store then rescales working->receiver scale, which DIVIDES the saturation sentinel
      *> back down and so destroys the evidence the receiver's digit-capacity check exists to see. That is why the
      *> saturation was SILENT rather than a size error. ReceiverContext.FloatWorkingScale now caps the working
      *> scale at the receiver's Int128 headroom (ws <= 38 - integer digits), which makes a value that FITS never
      *> saturate and a value that does NOT always trip the capacity check.
      *>
      *> SIBLING 1 - NumericRenderer#Power reaches the SAME quantizer with the SAME formula, so ** carried the
      *> identical defect: 10 ** 30 into PIC 9(31) stored 0170141183460469231731687303715. 8.8.1.2 r6 places no
      *> exactness requirement on a native exponentiation and 8.8.1.3 makes native arithmetic implementor-defined,
      *> so only the MAGNITUDE is asserted here - a saturated result differs in the first digit.
      *>
      *> SIBLING 2 - the receiver-less ** relation, the exact shape of the headroom golden's EXP10 case: with no
      *> receiver there is no scale to quantize to, both sides saturated to the same Int128.MaxValue, and two
      *> values a FACTOR OF TEN apart compared EQUAL. 8.8.4.2.4 makes a native comparison proceed by the rules of
      *> native arithmetic, and 15.4.1 leaves the returned value's representation to the implementor - WiseOwl COBOL's
      *> determination is binary64, so 10**30 and 10**31 are distinct and the relation is FALSE.
      *>
      *> SIBLING 3 - a value that genuinely EXCEEDS the receiver must raise the size error condition, never store a
      *> saturated one. 14.7.5 case 5 makes an out-of-range native intermediate a size error condition when the
      *> implementor defines that range as checked; EXP(700) is about 1E+304 and cannot fit PIC 9(31).
      *>
      *> SIBLING 4 - the receiver-less TEXT channel. This printed 170141183460469231731687303715.884105727 - the
      *> saturation sentinel rendered as if it were the value. docs/CONFORMANCE.md's 15.4.1 / 14.9.11.4 GR1
      *> determination already required that a FLOAT-valued function render through the same shortest-round-trip
      *> CobolFloat.Display a COMP-2 item does; the working-scale form silently broke it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB13SIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(31).
       01 S PIC X(10) VALUE "1E+20".
       PROCEDURE DIVISION.
      *> SIBLING 5 - the NUMVAL family carried PB5's ORIGINAL clamp, unswept: the runtime returned long and
      *> saturated at long.MaxValue, so with the >= 6 / >= 9 working floor an ordinary argument overflowed it.
      *> FUNCTION NUMVAL-F("1E+20") returned 9223372036 - ten orders of magnitude out, with NO size error - where
      *> 15.69.4 r2 requires "an approximation of the numeric value represented by argument-1". 10**20 is exact in
      *> Int128 (21 digits of 38) so the value is asserted exactly, not as a range.
           COMPUTE R = FUNCTION NUMVAL-F(S)
               ON SIZE ERROR DISPLAY "NVF=SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "NVF=NO-SIZE-ERROR"
           END-COMPUTE
           IF R = 100000000000000000000
              DISPLAY "NVF=EXACT"
           ELSE
              DISPLAY "NVF=WRONG"
           END-IF
           COMPUTE R = 10 ** 30
               ON SIZE ERROR DISPLAY "POW30=SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "POW30=NO-SIZE-ERROR"
           END-COMPUTE
           IF R > 999999999999999000000000000000
              AND R < 1000000000000001000000000000000
              DISPLAY "POW30=IN-RANGE"
           ELSE
              DISPLAY "POW30=WRONG"
           END-IF
           IF 10 ** 30 = 10 ** 31
              DISPLAY "POW-DISTINCT=NO"
           ELSE
              DISPLAY "POW-DISTINCT=YES"
           END-IF
           COMPUTE R = FUNCTION EXP(700)
               ON SIZE ERROR DISPLAY "EXP700=SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "EXP700=NO-SIZE-ERROR"
           END-COMPUTE
           DISPLAY "E31=[" FUNCTION EXP10(31) "]"
           GOBACK.
END PROGRAM PB13SIB.
*>--- test
*> id: pb3839_numval_f_one_value
*> rules: [RV-15.69.4-2, GR-14.7.4.3-2, GR-14.7.4.3-3, GR-14.7.4.3-4, GR-14.7.4.3-5, GR-14.7.4.3-6, GR-14.7.4.3-8, GR-14.7.4.3-9, GR-14.7.4.3-10]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> PB3839 - NUMVAL-F HAS ONE VALUE, WHATEVER READS IT. 15.69.4 r2 makes the native returned value "an
      *> approximation of the numeric value represented by argument-1" and 15.4.1 leaves "the characteristics and
      *> representation of the returned value" to the implementor, so the native DIGITS are the implementor's
      *> choice; WiseOwl COBOL's documented determination (docs/CONFORMANCE.md, item 92) is the exact parse,
      *> which is also the value 15.69.4 r3 requires under standard-decimal arithmetic. The expected values below
      *> are therefore DERIVED, not observed: the exact decimal value of the argument, rounded ONCE by the rule of
      *> the receiving statement - 14.7.4.1 puts the rounding "relative to the size provided for the resultant
      *> identifier" and 14.7.4.3 r2 makes a statement with no ROUNDED phrase TRUNCATION. Before PB3839 a
      *> fixed-point receiver was handed the parse truncated at max(receiver scale, 9) places and then rounded it
      *> AGAIN, a binary64 went to DISPLAY, a relation and a COMP-2, and so ROUNDED MODE AWAY-FROM-ZERO of
      *> NUMVAL-F("0.12340000000001") into a PIC 9V9(4) stored 0.1234 where NUMVAL (whose value 15.67.4 r1 fixes)
      *> stored 0.1235.
      *>
      *> Each leg fails on the old compiler for the reason named: A* (scale 4, every rounding mode and both
      *> signs) - the 9-place truncation; B* (scale 0, 9, 12 and a trailing-P receiver) - the same truncation at a
      *> receiver whose scale is at or above the floor; C* (an operand) - the value inside an expression;
      *> D* (DISPLAY) - the binary64 image where the value has more than 17 digits or an exponent; E* - a relation
      *> between two values 10**-20 apart, equal in binary64; F* - the COMP-2 landings, which must agree with the
      *> decimal literal of the same value (a MOVE rounds to nearest, COMPUTE with no ROUNDED phrase truncates -
      *> CONFORMANCE.md item 81 - and the function must do exactly what the literal does).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3839NVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R4   PIC S9V9(4)  SIGN LEADING SEPARATE.
       01 R0   PIC S9(3)    SIGN LEADING SEPARATE.
       01 R9   PIC S9V9(9)  SIGN LEADING SEPARATE.
       01 R12  PIC S9V9(12) SIGN LEADING SEPARATE.
       01 RP   PIC S9(2)P(2) SIGN LEADING SEPARATE.
       01 F1   COMP-2.
       01 F2   COMP-2.
       01 F3   COMP-2.
       01 F4   COMP-2.
       PROCEDURE DIVISION.
      *> A: scale 4, +0.12340000000001 and -0.12340000000001, every rounding mode.
           COMPUTE R4 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A1=" R4.
           COMPUTE R4 ROUNDED MODE NEAREST-AWAY-FROM-ZERO = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A2=" R4.
           COMPUTE R4 ROUNDED MODE NEAREST-EVEN = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A3=" R4.
           COMPUTE R4 ROUNDED MODE NEAREST-TOWARD-ZERO = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A4=" R4.
           COMPUTE R4 ROUNDED MODE TOWARD-GREATER = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A5=" R4.
           COMPUTE R4 ROUNDED MODE TOWARD-LESSER = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A6=" R4.
           COMPUTE R4 ROUNDED MODE TRUNCATION = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A7=" R4.
           COMPUTE R4 = FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "A8=" R4.
           COMPUTE R4 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("-0.12340000000001").
           DISPLAY "A9=" R4.
           COMPUTE R4 ROUNDED MODE TOWARD-GREATER = FUNCTION NUMVAL-F("-0.12340000000001").
           DISPLAY "A10=" R4.
           COMPUTE R4 ROUNDED MODE TOWARD-LESSER = FUNCTION NUMVAL-F("-0.12340000000001").
           DISPLAY "A11=" R4.
           COMPUTE R4 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("1.2340000000001E-1").
           DISPLAY "A12=" R4.
      *> B: scale 0, 9, 12 and a trailing-P receiver (a digit position left of the point).
           COMPUTE R0 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("12.0000000001").
           DISPLAY "B1=" R0.
           COMPUTE R9 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("0.1234567890001").
           DISPLAY "B2=" R9.
           COMPUTE R12 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("0.1234567890123456").
           DISPLAY "B3=" R12.
           COMPUTE RP ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("1200.00000000001").
           DISPLAY "B4=" RP.
      *> C: the same reference as an operand of an expression.
           COMPUTE R4 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("0.12340000000001") + 0.
           DISPLAY "C1=" R4.
           COMPUTE R4 ROUNDED MODE AWAY-FROM-ZERO = FUNCTION NUMVAL-F("0.12340000000001") * 1.
           DISPLAY "C2=" R4.
      *> D: DISPLAY, the exact value in the temporary item it describes (item 92, kb/Work PB3514: trailing zeros dropped, a 9- or 20-position item or its own digits).
           DISPLAY "D1=" FUNCTION NUMVAL-F("0.12340000000001").
           DISPLAY "D2=" FUNCTION NUMVAL-F("5E+30").
           DISPLAY "D3=" FUNCTION NUMVAL-F("1.5E-12").
           DISPLAY "D4=" FUNCTION NUMVAL-F("-3.25").
           DISPLAY "D5=" FUNCTION NUMVAL-F("12345678901234567890E-20").
      *> E: two values 10**-20 apart are different values, and NUMVAL-F agrees with NUMVAL (15.67.4 r1).
           IF FUNCTION NUMVAL-F("0.12345678901234567891") = FUNCTION NUMVAL-F("0.12345678901234567892")
               DISPLAY "E1=EQUAL"
           ELSE
               DISPLAY "E1=DIFFERENT"
           END-IF.
           IF FUNCTION NUMVAL-F("0.12345678901234567891") < FUNCTION NUMVAL-F("0.12345678901234567892")
               DISPLAY "E2=LESS"
           ELSE
               DISPLAY "E2=NOT-LESS"
           END-IF.
           IF FUNCTION NUMVAL-F("0.12340000000001") = FUNCTION NUMVAL("0.12340000000001")
               DISPLAY "E3=EQUAL"
           ELSE
               DISPLAY "E3=DIFFERENT"
           END-IF.
      *> F: a COMP-2 receives what the decimal literal of the same value is given, statement by statement.
           MOVE FUNCTION NUMVAL-F("0.12340000000001") TO F1.
           MOVE 0.12340000000001 TO F2.
           COMPUTE F3 = FUNCTION NUMVAL-F("0.12340000000001").
           COMPUTE F4 = 0.12340000000001.
           IF F1 = F2
               DISPLAY "F1=SAME"
           ELSE
               DISPLAY "F1=DIFFERENT"
           END-IF.
           IF F3 = F4
               DISPLAY "F2=SAME"
           ELSE
               DISPLAY "F2=DIFFERENT"
           END-IF.
           GOBACK.
       END PROGRAM PB3839NVF.
*>--- test
*> id: pb3839_numval_f_beyond_the_sdidi
*> rules: [RV-15.69.4-2, GR-14.7.5-5, GR-14.7.5-L2.1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> PB3839 - the range of NUMVAL-F's representation. 15.69.3 r1 admits an exponent of up to four digits and sets no
      *> bound on the magnitude under native arithmetic (15.95.4 r1 b 6 reports a magnitude past the intermediate
      *> data item's capacity only for the STANDARD modes), and 15.69.4 r2 makes the native returned value an
      *> approximation whose characteristics and representation 15.4.1 leaves to the implementor. WiseOwl COBOL's
      *> representation is the exact parse on the standard-decimal intermediate (docs/CONFORMANCE.md, item 92), whose
      *> range ends at an adjusted exponent of 6144, so NUMVAL-F("1E+7000") is outside the intermediate data item the
      *> implementor chose. 14.7.5 case 5 makes that the size error condition: "if native arithmetic is in effect
      *> and the implementor defines that the range of values allowed for the intermediate data item is to be
      *> checked, when an arithmetic operation on the intermediate data item would cause the new value to be outside
      *> of the allowed range" - and with ON SIZE ERROR written, 14.7.5 rule 1 leaves the resultant UNCHANGED.
      *> S1 fails on a compiler that returns a saturated or binary64 value (a size error raised only by the
      *> receiver's capacity, or none at all for a floating-point receiver); S2 is the in-range control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3839NVFRANGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R4   PIC S9(3)V9(4) SIGN LEADING SEPARATE VALUE 7.
       01 F1   COMP-2 VALUE 5.
       PROCEDURE DIVISION.
           COMPUTE R4 = FUNCTION NUMVAL-F("1E+7000")
               ON SIZE ERROR DISPLAY "S1=SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "S1=NO-SIZE-ERROR"
           END-COMPUTE.
           DISPLAY "R1=" R4.
           COMPUTE F1 = FUNCTION NUMVAL-F("1E+7000")
               ON SIZE ERROR DISPLAY "S3=SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "S3=NO-SIZE-ERROR"
           END-COMPUTE.
           DISPLAY "R3=" F1.
           COMPUTE R4 = FUNCTION NUMVAL-F("1E+2")
               ON SIZE ERROR DISPLAY "S2=SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "S2=NO-SIZE-ERROR"
           END-COMPUTE.
           DISPLAY "R2=" R4.
           GOBACK.
       END PROGRAM PB3839NVFRANGE.
