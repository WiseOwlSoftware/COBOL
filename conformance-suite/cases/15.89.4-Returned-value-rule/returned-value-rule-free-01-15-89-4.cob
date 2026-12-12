*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb253_prose_float_sdidi_container_2014
*> rules: [RV-15.89.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB253 — under ARITHMETIC IS STANDARD-DECIMAL the PROSE float family's returned value is
      *> CONTAINED IN an SDIDI in EVERY reference context, not only when a fixed-point arithmetic receiver
      *> happens to be present. ISO 15.4.1: "When standard-decimal arithmetic or standard-binary arithmetic is
      *> in effect, the returned value for numeric and integer functions is contained in a temporary standard
      *> data item in the intermediate form defined for the arithmetic mode in effect" — unconditional on the
      *> shape of whatever consumes the value; and 8.8.1.5.1 makes the mode "a method of evaluating an
      *> arithmetic expression, an arithmetic statement, the SUM clause, and certain integer and numeric
      *> functions as specified in 15.4.1". 15.4.1's last paragraph ("When a numeric or integer function does
      *> not have an equivalent arithmetic expression, its returned value is implementor-defined") exempts the
      *> VALUE — the binary64 approximation this family computes — never the CONTAINER.
      *> The family with no equivalent arithmetic expression and no SDIDI body is ACOS/ASIN/ATAN/COS/SIN/TAN/
      *> LOG/LOG10/RANDOM; the defect made the SDIDI arm unreachable for every receiver-less or float-receiver
      *> reference, so the raw binary64 escaped into the text, MOVE-source, float-receiver and relation channels.
      *>
      *> HAND-DERIVED EXPECTATIONS.
      *> TINY is the exact scale-20 value 1E-20; ScaledToDouble gives the binary64 nearest 1E-20. For that
      *> argument x, sin x = x - x**3/6, tan x = x + x**3/3 and atan x = x - x**3/3, and |x**3/3| ~ 3.3E-61 is
      *> some 25 decades below the ULP of x (~1.6E-36), so each rounds to x itself in binary64. The conversion of a function's
      *> implementor-defined approximation (15.4.1) is the shortest round-trip decimal identity, so the SDIDI is exactly 1E-20
      *> and its 15.4.1 item-92 text is a fixed-point digit string (DISPLAY: .00000000000000000001, the 20-position item
      *> that value describes, kb/Work PB3514; the text channels: 0.00000000000000000001) — NEVER the
      *> binary64 E-notation "1E-20" the un-contained value printed.
      *> COS(0) = 1 exactly, and ACOS(1) / ASIN(0) / LOG(1) / LOG10(1) are 0 exactly (each an exact
      *> binary64 result), so their SDIDI texts are "1" and "0".
      *> Storing the SDIDI 1E-20 into PIC SV9(20) is exact: unscaled 1, DISPLAY image 19 zeros then the
      *> overpunched +1 ("A").
      *> The large-magnitude legs pin the 15.4.1 INVARIANT rather than an implementor-defined digit string:
      *> "the returned value is the same for all instances of a given function within a single execution of the
      *> runtime element so long as the value and order of the arguments, the collating sequence, and the locale
      *> are unchanged". Before the fix `MOVE FUNCTION TAN(NEARHALF)` landed 16331239353195368.96 (the
      *> binary64 x 10**scale artifact) while `COMPUTE ... = FUNCTION TAN(NEARHALF)` landed 16331239353195370.00
      *> — two returned values for one function and one argument in one run.
      *> RANDOM's seeded form restarts the sequence (15.75.3), so two seeded references share an argument and
      *> owe the same returned value in both channels.
      *> NEARHALF is pi/2 to 30 places, so its tangent is the reciprocal of NEARHALF - pi/2 = -7.51E-31:
      *> 1.3308E+30, which B1 / B2 hold in 31 integer digits (kb/Work PB1041 - the body used to answer
      *> for NEARHALF's binary64, 1.63E+16, and a receiver sized for THAT value truncated the real one).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB253SD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TINY     PIC SV9(20) VALUE 0.00000000000000000001.
       01 NEARHALF PIC S9V9(30) VALUE 1.570796326794896619231321691639.
       01 T1       PIC SV9(20).
       01 T2       PIC SV9(20).
       01 B1       PIC S9(31).
       01 B2       PIC S9(31).
       01 FL       USAGE COMP-2.
       01 FL2      USAGE COMP-2.
       PROCEDURE DIVISION.
       MAIN.
      *> 1 — the item-92 TEXT channel renders the SDIDI, not a binary64.
           DISPLAY "SIN-T=" FUNCTION SIN(TINY)
           DISPLAY "TAN-T=" FUNCTION TAN(TINY)
           DISPLAY "ATAN-T=" FUNCTION ATAN(TINY)
           DISPLAY "COS-T=" FUNCTION COS(0)
           DISPLAY "ACOS-T=" FUNCTION ACOS(1)
           DISPLAY "ASIN-T=" FUNCTION ASIN(0)
           DISPLAY "LOG-T=" FUNCTION LOG(1)
           DISPLAY "LOG10-T=" FUNCTION LOG10(1)
      *> 2 — the MOVE-source channel and the arithmetic-receiver channel deliver ONE returned value.
           MOVE FUNCTION SIN(TINY) TO T1
           COMPUTE T2 = FUNCTION SIN(TINY)
           DISPLAY "SIN-MOVE=" T1
           DISPLAY "SIN-COMP=" T2
           MOVE FUNCTION TAN(NEARHALF) TO B1
           COMPUTE B2 = FUNCTION TAN(NEARHALF)
           IF B1 = B2
               DISPLAY "TAN-CHANNELS-AGREE"
           ELSE
               DISPLAY "TAN-CHANNELS-DIFFER " B1 " " B2
           END-IF
      *> 3 — the float-receiver channels land that same value: a MOVE and a COMPUTE into FLOAT-LONG receivers
      *> hold one binary64. (They are not compared with the function itself: a float ITEM enters the SDIDI by
      *> its exact binary value, 8.8.1.5.1's conversion as WiseOwl defines it, and the double nearest 1E-20 is
      *> 9.99999999999999945...E-21, not the SDIDI 1E-20 the function returned.)
           MOVE FUNCTION SIN(TINY) TO FL
           COMPUTE FL2 = FUNCTION SIN(TINY)
           IF FL = FL2
               DISPLAY "FLOAT-CHANNEL-AGREES"
           ELSE
               DISPLAY "FLOAT-CHANNEL-DIFFERS"
           END-IF
           IF FUNCTION TAN(NEARHALF) = B1
               DISPLAY "RELATION-CHANNEL-AGREES"
           ELSE
               DISPLAY "RELATION-CHANNEL-DIFFERS"
           END-IF
      *> 4 — RANDOM (15.75.3 seeded form) across the same two channels.
           MOVE FUNCTION RANDOM(7) TO T1
           COMPUTE T2 = FUNCTION RANDOM(7)
           IF T1 = T2
               DISPLAY "RANDOM-CHANNELS-AGREE"
           ELSE
               DISPLAY "RANDOM-CHANNELS-DIFFER " T1 " " T2
           END-IF
           GOBACK.
END PROGRAM PB253SD.
*>--- test
*> id: pb253_prose_float_sdidi_container_2023
*> rules: [RV-15.89.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB253, the 2023 (default --std) edge — ARITHMETIC IS STANDARD-DECIMAL, the same container
      *> rule as the 2014 twin: ISO 15.4.1 "When standard-decimal arithmetic or standard-binary arithmetic is
      *> in effect, the returned value for numeric and integer functions is contained in a temporary standard
      *> data item in the intermediate form defined for the arithmetic mode in effect", with 8.8.1.5.1 making
      *> the mode "a method of evaluating an arithmetic expression, an arithmetic statement, the SUM clause,
      *> and certain integer and numeric functions as specified in 15.4.1". The prose family (ACOS/ASIN/ATAN/
      *> COS/SIN/TAN/LOG/LOG10/RANDOM) has no equivalent arithmetic expression, so 15.4.1's last paragraph
      *> leaves its VALUE implementor-defined — but not its CONTAINER, which is what the receiver-shape-first
      *> arm order bypassed for every receiver-less or float-receiver reference.
      *>
      *> HAND-DERIVED: TINY is the exact scale-20 value 1E-20; for that argument the binary64 sin/tan/atan
      *> results ARE x (the x**3/3 term is ~25 decades below x's ULP), and the conversion of a function's approximation (15.4.1) into the SDIDI is
      *> the shortest round-trip decimal identity, so the SDIDI is exactly 1E-20 and its
      *> item-92 text is a fixed-point digit string (DISPLAY: .00000000000000000001, the item that value describes, kb/Work PB3514;
      *> the text channels: 0.00000000000000000001), never the binary64 E-notation "1E-20".
      *> ACOS(1) / ASIN(0) / LOG(1) / LOG10(1) are 0 exactly and COS(0) is 1 exactly.
      *> The large-magnitude leg pins 15.4.1's invariant instead of an implementor-defined digit string: "the
      *> returned value is the same for all instances of a given function within a single execution of the
      *> runtime element so long as the value and order of the arguments, the collating sequence, and the
      *> locale are unchanged" — before the fix the MOVE channel landed 16331239353195368.96 and the
      *> arithmetic-receiver channel 16331239353195370.00 for the SAME call.
      *> NEARHALF is pi/2 to 30 places, so its tangent is the reciprocal of NEARHALF - pi/2 = -7.51E-31:
      *> 1.3308E+30, which B1 / B2 hold in 31 integer digits (kb/Work PB1041 - the body used to answer
      *> for NEARHALF's binary64, 1.63E+16, and a receiver sized for THAT value truncated the real one).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB253S3.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TINY     PIC SV9(20) VALUE 0.00000000000000000001.
       01 NEARHALF PIC S9V9(30) VALUE 1.570796326794896619231321691639.
       01 T1       PIC SV9(20).
       01 T2       PIC SV9(20).
       01 B1       PIC S9(31).
       01 B2       PIC S9(31).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SIN-T=" FUNCTION SIN(TINY)
           DISPLAY "ATAN-T=" FUNCTION ATAN(TINY)
           DISPLAY "ACOS-T=" FUNCTION ACOS(1)
           DISPLAY "COS-T=" FUNCTION COS(0)
           MOVE FUNCTION SIN(TINY) TO T1
           COMPUTE T2 = FUNCTION SIN(TINY)
           DISPLAY "SIN-MOVE=" T1
           DISPLAY "SIN-COMP=" T2
           MOVE FUNCTION TAN(NEARHALF) TO B1
           COMPUTE B2 = FUNCTION TAN(NEARHALF)
           IF B1 = B2
               DISPLAY "TAN-CHANNELS-AGREE"
           ELSE
               DISPLAY "TAN-CHANNELS-DIFFER " B1 " " B2
           END-IF
           IF FUNCTION TAN(NEARHALF) = B1
               DISPLAY "RELATION-CHANNEL-AGREES"
           ELSE
               DISPLAY "RELATION-CHANNEL-DIFFERS"
           END-IF
           GOBACK.
END PROGRAM PB253S3.
*>--- test
*> id: pb253_prose_float_standard_container
*> rules: [RV-15.89.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB253, the 2002 edge — ARITHMETIC IS STANDARD (11.9.5; the 2002 mode, obsolete at 2014 and
      *> removed at 2023) uses the standard intermediate data item, which for these operands IS the
      *> standard-decimal form, so it reaches the SAME container rule as STANDARD-DECIMAL: ISO 15.4.1 "When
      *> standard-decimal arithmetic or standard-binary arithmetic is in effect, the returned value for numeric
      *> and integer functions is contained in a temporary standard data item in the intermediate form defined
      *> for the arithmetic mode in effect". The renderer's mode predicate is the ONE set
      *> (ArithmeticModes.IsDecimalEngine), and this golden is what keeps the 2002 spelling inside it: the
      *> defect made the SDIDI arm unreachable for every receiver-less or float-receiver reference at BOTH
      *> spellings, and a 2014-only golden would have proved only half of that.
      *>
      *> HAND-DERIVED: TINY is the exact scale-20 value 1E-20. For that argument sin x = x - x**3/6 and
      *> tan x = x + x**3/3 with |x**3/3| ~ 3.3E-61, some 25 decades below the ULP of x (~1.6E-36), so each
      *> binary64 result IS x. The conversion of a function's approximation (15.4.1) is the shortest round-trip decimal
      *> identity, so the SDIDI is exactly 1E-20 and its 15.4.1 item-92 text is a fixed-point digit string
      *> (DISPLAY: .00000000000000000001, the item that value describes, kb/Work PB3514; the text channels:
      *> 0.00000000000000000001) — never the binary64 E-notation "1E-20" the un-contained value printed. The
      *> scale-20 store of that SDIDI is exact: unscaled 1, DISPLAY image 19 zeros then the overpunched +1.
      *> The MOVE-source and arithmetic-receiver channels must then agree, per 15.4.1's "the returned value is
      *> the same for all instances of a given function within a single execution of the runtime element so
      *> long as the value and order of the arguments, the collating sequence, and the locale are unchanged".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB253ST.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TINY PIC SV9(20) VALUE 0.00000000000000000001.
       01 T1   PIC SV9(20).
       01 T2   PIC SV9(20).
       01 FL   USAGE COMP-2.
       01 FL2  USAGE COMP-2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SIN-T=" FUNCTION SIN(TINY)
           DISPLAY "TAN-T=" FUNCTION TAN(TINY)
           MOVE FUNCTION SIN(TINY) TO T1
           COMPUTE T2 = FUNCTION SIN(TINY)
           DISPLAY "SIN-MOVE=" T1
           DISPLAY "SIN-COMP=" T2
      *> The float-receiver channels land that same value: a MOVE and a COMPUTE into FLOAT-LONG receivers hold
      *> one binary64. (They are not compared with the function itself: a float ITEM enters the SDIDI by its
      *> exact binary value, 8.8.1.5.1's conversion as WiseOwl defines it, and the double nearest 1E-20 is
      *> 9.99999999999999945...E-21, not the SDIDI 1E-20 the function returned.)
           MOVE FUNCTION SIN(TINY) TO FL
           COMPUTE FL2 = FUNCTION SIN(TINY)
           IF FL = FL2
               DISPLAY "FLOAT-CHANNEL-AGREES"
           ELSE
               DISPLAY "FLOAT-CHANNEL-DIFFERS"
           END-IF
           GOBACK.
END PROGRAM PB253ST.
