*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb56_dec_carrier_intrinsics
*> rules: [RV-15.4.1-L2.1, RV-15.8.4-1, RV-15.9.4-1, RV-15.10.4-1, RV-15.11.4-1, RV-15.20.4-1, RV-15.34.4-1, RV-15.55.4-1, RV-15.56.4-1, RV-15.62.4-1, RV-15.74.4-1, RV-15.81.4-1, RV-15.98.4-1, FMT-15.86.2, FMT-15.98.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.4.1 r1 under ARITHMETIC IS STANDARD-DECIMAL — the Dec-carrier intrinsic bodies
      *> (fix-queue PB56). "The returned value shall equal the value of the equivalent arithmetic
      *> expression": every line below derives from the function's own EAE evaluated on the SDIDI
      *> (§2023:8.8.1.5.2), with NO argument quantization — the interim landing truncated Dec operands at
      *> working scale 6, so SIGN(A9 − 0) of a 1e-9 operand returned 0 where §2023:15.81.4 RV1a says +1.
      *> Derivations: SIGN(1e-9)=+1 · MAX(1e-9, 0)=1e-9 · MOD(1e-9·10^40, 7)=3 (§2023:15.64.3 AR1
      *> integers; §2023:15.64.4 RV1: 10^31 − 7·INTEGER(10^31/7) = 3; quantized at scale 9 it needs 40 digits, past Int128) · MEDIAN(2e-9 4e-9 9e-9)=4e-9 · VARIANCE(1 2 3)=2/3
      *> (VARIANCE, §2023:15.98.4: ((1−2)²+0+1)/3), stored truncating into 9V9(5) → 0.66666 · ANNUITY(0, 4)=1/4
      *> (§2023:15.9.4 RV1 rate-zero arm) · PRESENT-VALUE(1, 8 8)=8/2+8/4=6 (§2023:15.74.4 RV1) ·
      *> STANDARD-DEVIATION(2 2 2)=√0=0. The four financial/statistical functions were COBOL0899-
      *> staged under the standard modes until these SDIDI evaluations existed; this golden is the
      *> unstaging's proof, and the former negative fixture arith-standard-intrinsic-staged.cob
      *> retired with the stage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB56DEC.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A9  PIC S9V9(9) VALUE 0.000000001.
       01 SG  PIC +9.
       01 E9  PIC 9.9(9).
       01 EM  PIC 9.9(9).
       01 ED  PIC 9.9(9).
       01 VA  PIC 9.9(5).
       01 AN  PIC 9.99.
       01 PV  PIC 9.
       01 SDV PIC 9.9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE SG = FUNCTION SIGN(A9 - 0)
           DISPLAY "SG=" SG
           COMPUTE E9 = FUNCTION MAX(A9 - 0, 0)
           DISPLAY "MX=" E9
           COMPUTE EM = FUNCTION MOD(A9 * 10 ** 40, 7)
           DISPLAY "MO=" EM
           COMPUTE ED = FUNCTION MEDIAN(A9 * 2, A9 * 4, A9 * 9)
           DISPLAY "ME=" ED
           COMPUTE VA = FUNCTION VARIANCE(1, 2, 3)
           DISPLAY "VA=" VA
           COMPUTE AN = FUNCTION ANNUITY(0, 4)
           DISPLAY "AN=" AN
           COMPUTE PV = FUNCTION PRESENT-VALUE(1, 8, 8)
           DISPLAY "PV=" PV
           COMPUTE SDV = FUNCTION STANDARD-DEVIATION(2, 2, 2)
           DISPLAY "SD=" SDV
      *> The exponent lifts from the RAW operand (e^1e-9 = 1.000000001…, §2023:15.34.4 RV1's EAE over the
      *> exact §2023:15.27.3 RV3 E), and a prose-family result converts in per §2023:8.8.1.5.1 instead of
      *> quantizing (SQRT(4e-18) ≈ 2e-9) — the two sibling arms of the same landing defect.
           COMPUTE E9 = FUNCTION EXP(A9 - 0)
           DISPLAY "EX=" E9
           COMPUTE E9 = FUNCTION SQRT(A9 * A9 * 4)
           DISPLAY "SQ=" E9
      *> The prose family's exact-valued points are exact through the conversion (ACOS(1)=0, LOG(1)=0,
      *> LOG10(100)=2, COS(0)=1) and its approximations land through ONE final transfer at the
      *> receiver's mode — ASIN(1)=π/2 and ATAN(1)=π/4 truncate at scale 9 (…326, …163), where the
      *> old double-quantization rounded twice (…327).
           COMPUTE E9 = FUNCTION ACOS(1)
           DISPLAY "AC=" E9
           COMPUTE E9 = FUNCTION LOG(1)
           DISPLAY "LG=" E9
           COMPUTE E9 = FUNCTION LOG10(100)
           DISPLAY "L1=" E9
           COMPUTE E9 = FUNCTION ASIN(1)
           DISPLAY "AS=" E9
           COMPUTE E9 = FUNCTION ATAN(1)
           DISPLAY "AT=" E9
           COMPUTE E9 = FUNCTION COS(0)
           DISPLAY "CO=" E9
           GOBACK.
END PROGRAM PB56DEC.
*>--- test
*> id: pb251_numval_native_value_fixed
*> rules: [RV-15.4.1-L2.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB251 - NUMVAL and NUMVAL-C return the value their DEFINITION fixes, in EVERY arithmetic mode, so the
      *> NATIVE answers on this page are the SAME answers pb60_numval_standard_decimal prints for the same
      *> references. 15.4.1 grants an implementor-defined returned value only "unless otherwise specified in the
      *> function definition", and 15.67.4 r1 / 15.68.4 r1 are exactly such a specification, written once with no
      *> arithmetic-mode qualification: "The returned value is the numeric value represented by argument-1".
      *> Under native arithmetic 15.4.1 leaves the implementor "the characteristics and representation of the
      *> returned value" - never its VALUE - so the SDIDI is the representation chosen here: it is the only one
      *> that holds every 15.67.3 r3-conforming argument (31 digits native, 34 standard) without a working scale.
      *>
      *> MEASURED BEFORE THE FIX (the native lane materialized the value at max(receiver scale, 6) fraction
      *> digits, capped at the Int128 headroom - so a function answered differently depending on the SHAPE of the
      *> receiver it was written for, and lost digits wherever no receiver scale was there to inherit):
      *>     RAW  1.234567          OPD  001234560         I31  1234567890123456789012345678901.000000
      *>     RAWC 1234.567890       CV   0.123456
      *> No compile-time working scale can fix that: an argument with i integer digits needs i + ws digits in the
      *> Int128 carrier, and 15.67.3 r3 permits i = 31, so the only ws safe for EVERY conforming argument is 7 -
      *> while NUMVAL("0.123456789") needs 9. The carrier is the fix; a bigger floor is not.
      *>
      *> RAW/RAWC/CV: the receiver-less DISPLAY channel - the exact value in the temporary item it describes (item 92, kb/Work PB3514).
      *> OPD:   THE LEG A RECEIVER DOES NOT PROTECT. The receiver bounds the STATEMENT result, not an OPERAND's
      *>        precision: r1 fixes NUMVAL("0.1234567") at 1234567 x 10**-7, so x 10**7 is 1234567 exactly in a
      *>        PIC 9(9) receiver whose own scale is 0.
      *> I31/D31: 15.67.3 r3 admits 31 TOTAL digits under native, at either end of the decimal separator, and r1
      *>        fixes both values. These are the two ends no single working scale can serve at once: I31 needs
      *>        ws = 0 to fit the Int128 carrier and D31 needs ws = 31. D31 is written in the bare ". digit"
      *>        alternative of r1 because a leading zero is itself a digit - "0." + 31 digits is 32, which r3
      *>        rejects.
      *> C32:   the 32nd digit exceeds the r3 cap - EC-ARGUMENT-FUNCTION, checking off -> the 15.3 default 0.
      *>        (The cap is the digitCap the emitter derives from the arithmetic mode; the standard-decimal twin
      *>        takes 34 by 15.67.3 r4, which is why C32 is native-only and N34 lives in the SD golden.)
      *> SC/NG/SP/MM: the parsed scale is kept (1.500); r2 negates on CR and on a minus sign; r2 ignores leading
      *>        and pre-digit embedded spaces; "-12-" conforms to NEITHER r1 format -> the 15.3 default 0.
      *> REL/MV20/MAX/SUM/SUB/MVX/MVED/EVAL: the value flows through every channel at its own scale - a relation,
      *>        a MOVE at 20 fraction digits, an intrinsic argument, an addition, a subscript, a DISPLAY text
      *>        operand, a numeric-edited MOVE and an EVALUATE subject. Same lines as the SD golden prints.
      *> RAWF:  15.69.4 r2 gives NUMVAL-F - and only NUMVAL-F - "an approximation" under native arithmetic,
      *>        which is why r3 has to state the standard-decimal value separately. The approximation is the
      *>        implementor's to choose (15.4.1) and this compiler chooses r3's value (PB3839, CONFORMANCE.md
      *>        item 92), so it prints the same 41 exact digits the SD golden prints - no receiver, no mode, no
      *>        channel changes the value. (Before PB3839 this line printed the binary64 image 1E+40.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB251NVNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R9   PIC S9(9)V9(9).
       01 E9   PIC -(9)9.9(9).
       01 R20  PIC S9V9(20).
       01 E20  PIC -9.9(20).
       01 RI   PIC 9(9).
       01 ED   PIC $$$,$$9.99.
       01 TBL.
          05 FILLER PIC X(5) VALUE "ABCDE".
       01 TBR REDEFINES TBL.
          05 EL PIC X OCCURS 5.
       PROCEDURE DIVISION.
           DISPLAY "RAW=" FUNCTION NUMVAL("1.2345678").
           DISPLAY "RAWC=" FUNCTION NUMVAL-C("$1,234.5678901234", "$").
           DISPLAY "CV=" FUNCTION NUMVAL-C("$0.1234567", "$").
           COMPUTE RI = FUNCTION NUMVAL("0.1234567") * 10000000.
           DISPLAY "OPD=" RI.
           DISPLAY "I31=" FUNCTION NUMVAL("1234567890123456789012345678901").
           DISPLAY "D31=" FUNCTION NUMVAL(".1234567890123456789012345678901").
           DISPLAY "C32=" FUNCTION NUMVAL("12345678901234567890123456789012").
           DISPLAY "SC=" FUNCTION NUMVAL("1.500").
           DISPLAY "NG=" FUNCTION NUMVAL("0.5CR").
           DISPLAY "SP=" FUNCTION NUMVAL(" - 0.5 ").
           DISPLAY "MM=" FUNCTION NUMVAL("-12-").
           IF FUNCTION NUMVAL("1.2345678") = 1.2345678
               DISPLAY "REL=EQ"
           ELSE
               DISPLAY "REL=NE"
           END-IF.
           MOVE FUNCTION NUMVAL("0.12345678901234567890") TO R20.
           MOVE R20 TO E20.
           DISPLAY "MV20=" E20.
           COMPUTE R9 = FUNCTION MAX(FUNCTION NUMVAL("1.5"), 2, 1.75).
           MOVE R9 TO E9.
           DISPLAY "MAX=" E9.
           COMPUTE R9 = FUNCTION NUMVAL("2.5") + FUNCTION NUMVAL("0.000000015").
           MOVE R9 TO E9.
           DISPLAY "SUM=" E9.
           DISPLAY "SUB=" EL(FUNCTION NUMVAL("3")).
           DISPLAY "MVX=[" FUNCTION NUMVAL("-1.2345678") "]".
           MOVE FUNCTION NUMVAL-C("$1,234.567", "$") TO ED.
           DISPLAY "MVED=" ED.
           EVALUATE FUNCTION NUMVAL("0.5")
               WHEN 0.5 DISPLAY "EVAL=HALF"
               WHEN OTHER DISPLAY "EVAL=OTHER"
           END-EVALUATE.
           DISPLAY "RAWF=" FUNCTION NUMVAL-F("1E+40").
           GOBACK.
       END PROGRAM PB251NVNAT.
*>--- test
*> id: pb60_numval_standard_decimal
*> rules: [RV-15.4.1-L2.2, AR-15.67.3-4, RV-15.67.4-1, RV-15.69.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB60 (RV-15.67.4-1a) - the NUMVAL family under ARITHMETIC IS STANDARD-DECIMAL returns the SDIDI
      *> exactly at the parsed scale. 15.4.1: under a standard mode "the returned value for numeric and
      *> integer functions is contained in a temporary standard data item in the intermediate form defined
      *> for the arithmetic mode in effect" - the SDIDI of 8.8.1.5.2 (34 digits); 15.67.4 r1 / 15.68.4 r1
      *> name that value outright ("the numeric value represented by argument-1") and 15.69.4 r3 says it
      *> for NUMVAL-F ("If standard-decimal arithmetic is in effect, the returned value is the numeric
      *> value represented by argument-1" - r2 grants NATIVE arithmetic only an approximation).
      *> RAW/RAWC/RAWF: the receiver-less DISPLAY channel - before this landing the standard-mode value
      *>        rode the native Int128 projection at the item-92 working scale (1.234567 / 1234.567890 /
      *>        0.001234567); DISPLAY shows the SDIDI value in the temporary item it describes (item 92, kb/Work PB3514).
      *> N34:   a 34-digit argument is legal under SD (15.67.3 r4) and exact (8.8.1.5.2's 34 digits) - the
      *>        native projection saturated its Int128 rescale and printed 170141183460469231731687303715884.105727.
      *> F40:   NUMVAL-F's E-exponent lifts through the ONE 8.8.1.5.2 r2 range check; 1E+40 is in range.
      *> SC:    the SDIDI keeps the parsed value (1.5: the trailing zeros of the scale are the text channels', item 92).
      *> NG/SP: 15.67.4 r2 - CR or a minus sign negates; leading/embedded-before-digit spaces ignored (r2).
      *> MM/C35: the reject projections are the native twins' - "-12-" conforms to neither r1 format and a
      *>        35th digit exceeds the r4 cap; both are EC-ARGUMENT-FUNCTION, checking off -> the 15.3 default 0.
      *> REL/MV20/CMF20/MAX/SUM/SUB/MVX/MVED/EVAL: the SDIDI value flows through every channel - a
      *>        relation, MOVE and COMPUTE at 20 fraction digits, as an argument (MAX routes to its Dec body),
      *>        in an SDIDI addition, as a subscript, MOVEd to alphanumeric (GR6a de-signed) and to a
      *>        numeric-edited receiver (MOVE truncation), and as an EVALUATE subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB60SDNUMVAL.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R9   PIC S9(9)V9(9).
       01 E9   PIC -(9)9.9(9).
       01 R20  PIC S9V9(20).
       01 E20  PIC -9.9(20).
       01 A20  PIC X(20).
       01 ED   PIC $$$,$$9.99.
       01 TBL.
          05 FILLER PIC X(5) VALUE "ABCDE".
       01 TBR REDEFINES TBL.
          05 EL PIC X OCCURS 5.
       PROCEDURE DIVISION.
           DISPLAY "RAW=" FUNCTION NUMVAL("1.2345678").
           DISPLAY "RAWC=" FUNCTION NUMVAL-C("$1,234.5678901234", "$").
           DISPLAY "RAWF=" FUNCTION NUMVAL-F("1.23456789012345E-3").
           DISPLAY "N34=" FUNCTION NUMVAL("1234567890123456789012345678901234").
           DISPLAY "F40=" FUNCTION NUMVAL-F("1E+40").
           DISPLAY "SC=" FUNCTION NUMVAL("1.500").
           DISPLAY "NG=" FUNCTION NUMVAL("0.5CR").
           DISPLAY "SP=" FUNCTION NUMVAL(" - 0.5 ").
           DISPLAY "MM=" FUNCTION NUMVAL("-12-").
           DISPLAY "C35=" FUNCTION NUMVAL("12345678901234567890123456789012345").
           IF FUNCTION NUMVAL("1.2345678") = 1.2345678
               DISPLAY "REL=EQ"
           ELSE
               DISPLAY "REL=NE"
           END-IF.
           MOVE FUNCTION NUMVAL("0.12345678901234567890") TO R20.
           MOVE R20 TO E20.
           DISPLAY "MV20=" E20.
           COMPUTE R20 = FUNCTION NUMVAL-F("12345678901234567890E-20").
           MOVE R20 TO E20.
           DISPLAY "CMF20=" E20.
           COMPUTE R9 = FUNCTION MAX(FUNCTION NUMVAL("1.5"), 2, 1.75).
           MOVE R9 TO E9.
           DISPLAY "MAX=" E9.
           COMPUTE R9 = FUNCTION NUMVAL("2.5") + FUNCTION NUMVAL-F("1.5E-8").
           MOVE R9 TO E9.
           DISPLAY "SUM=" E9.
           DISPLAY "SUB=" EL(FUNCTION NUMVAL("3")).
      *> (a MOVE of the NUMERIC function into A20 stood here until 2026-08-18: Table 16 makes a numeric function
      *> the Noninteger sender, kb/Work PB73 - the exact SDIDI value's text form shows through DISPLAY instead)
           DISPLAY "MVX=[" FUNCTION NUMVAL("-1.2345678") "]".
           MOVE FUNCTION NUMVAL-C("$1,234.567", "$") TO ED.
           DISPLAY "MVED=" ED.
           EVALUATE FUNCTION NUMVAL("0.5")
               WHEN 0.5 DISPLAY "EVAL=HALF"
               WHEN OTHER DISPLAY "EVAL=OTHER"
           END-EVALUATE.
           GOBACK.
       END PROGRAM PB60SDNUMVAL.
