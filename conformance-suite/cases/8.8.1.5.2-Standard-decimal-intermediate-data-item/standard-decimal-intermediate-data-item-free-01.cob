*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1606_float_item_conversion
*> rules: [GR-8.8.1.5.2-1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB1606 - ISO 8.8.1.5.1: "The mechanisms for conversion of data items described with a usage of
      *> float-short, float-long, or float-extended into standard-decimal intermediate data items are defined by
      *> the implementor." ISO 8.8.1.5.2 rule 1: "Any operand of an arithmetic expression that is not already in
      *> SDIDI form is converted into this form. If the operand value cannot be expressed exactly in an SDIDI, the
      *> value is rounded according to the rules in 11.9.11, INTERMEDIATE ROUNDING clause." WiseOwl COBOL's
      *> determination (docs/CONFORMANCE.md, section 3): a floating-point data item is converted by its EXACT
      *> binary value, rounded once to 34 significant digits under INTERMEDIATE ROUNDING (here the default,
      *> NEAREST-AWAY-FROM-ZERO), in EVERY position - beside an operator AND as the whole expression, which used to
      *> convert two different ways (a lone operand landed natively, an operand beside an operator through its
      *> shortest decimal image).
      *>
      *> HAND-DERIVED (exact rational arithmetic, no COBOL): the double nearest 0.1 is
      *> 0.1000000000000000055511151231257827021181583404541015625, so its SDIDI is
      *> 0.1000000000000000055511151231257827. Every leg below that lands it at a fixed scale truncates (14.7.4.3 r2
      *> and r10: no ROUNDED phrase is TRUNCATION): scale 19 .1000000000000000055, scale 31
      *> .1000000000000000055511151231257. The double nearest 0.29 is 0.28999999999999998001598555674718...,
      *> so scale 2 truncates to .28 and ROUNDED (nearest away from zero) gives .29, in either position; -0.29 is
      *> -0.28 (toward zero). FLOAT-SHORT 0.1 is the binary32 0.100000001490116119384765625 (exact in 27 digits), so
      *> scale 19 is .1000000014901161193. FLOAT-LONG 1.0E+30 is 1000000000000000019884624838656. 0.3 is
      *> 0.299999999999999988897769753748434595763...: its 34-digit SDIDI rounds the 35th digit 9 UP,
      *> 0.2999999999999999888977697537484346, and times 1000 (exact, 34 digits) is
      *> 299.9999999999999888977697537484346; less the 31-digit literal 299.9999999999999888977697537484 that is
      *> .0000000000000000000000000000346 (the 34th digit the rounding decided; truncating it would leave 345). Into a FLOAT-LONG receiver the SDIDI 0.1000000000000000055511151231257827
      *> is BELOW the double 0.1, so TRUNCATION (nearer to zero, 14.7.4.3 r10) is the double below, 0.09999999999999999,
      *> in either position, and ROUNDED gives the nearest double, 0.1; 0.5 is exact. The relation (8.8.4.2.4) compares
      *> the SDIDI 0.1000000000000000055511151231257827 with 0.1: GREATER, not equal.
      *> FT is 2**-50 = 8.8817841970012523233890533447265625E-16 exactly (35 digits, the 35th a 5): an exact TIE at
      *> the 34th digit, which NEAREST-AWAY-FROM-ZERO (the default) rounds UP, 8.881784197001252323389053344726563E-16,
      *> so times 1.0E+18 and less the 31-digit literal 888.1784197001252323389053344726 it is
      *> .0000000000000000000000000000563.
      *> Each leg can fail on its own: the lone and the +0 legs disagree if the two positions convert differently, the
      *> MOVE leg if the float read of a MOVE and of a COMPUTE differ, the ROUNDED leg if the conversion truncates
      *> to the shortest decimal before the receiver's mode applies.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606A.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F1   USAGE FLOAT-LONG VALUE 0.1.
01 F29  USAGE FLOAT-LONG VALUE 0.29.
01 FN   USAGE FLOAT-LONG VALUE -0.29.
01 F3   USAGE FLOAT-LONG VALUE 0.3.
01 FH   USAGE FLOAT-LONG VALUE 0.5.
01 FT   USAGE FLOAT-LONG VALUE 8.8817841970012523233890533447265625E-16.
01 FB   USAGE FLOAT-LONG VALUE 1.0E+30.
01 FS   USAGE FLOAT-SHORT VALUE 0.1.
01 G    USAGE FLOAT-LONG.
01 D19  PIC V9(19).
01 D31  PIC V9(31).
01 E31  PIC V9(31).
01 D2   PIC V99.
01 DN   PIC S9V99.
01 D34  PIC V9(31).
01 DI   PIC 9(31).
PROCEDURE DIVISION.
MAIN.
    COMPUTE D19 = F1
    DISPLAY "LONE=" D19
    COMPUTE D19 = F1 + 0
    DISPLAY "PLUS0=" D19
    COMPUTE D19 = F1 * 1
    DISPLAY "TIMES1=" D19
    ADD F1 TO 0 GIVING D19
    DISPLAY "GIVING=" D19
    MOVE F1 TO D19
    DISPLAY "MOVE=" D19
    COMPUTE D19 D31 = F1
    DISPLAY "MULTI=" D19 " " D31
    COMPUTE D31 = F1
    COMPUTE E31 = F1 + 0
    DISPLAY "D31=" D31
    IF D31 = E31 DISPLAY "D31-SAME" ELSE DISPLAY "D31-DIFFER" END-IF
    COMPUTE D2 = F29
    DISPLAY "TRUNC=" D2
    COMPUTE D2 = F29 + 0
    DISPLAY "TRUNC+0=" D2
    COMPUTE D2 ROUNDED = F29
    DISPLAY "ROUNDED=" D2
    COMPUTE D2 ROUNDED = F29 + 0
    DISPLAY "ROUNDED+0=" D2
    COMPUTE DN = FN
    DISPLAY "NEG=" DN
    COMPUTE D19 = FS
    DISPLAY "SHORT=" D19
    COMPUTE DI = FB
    DISPLAY "BIG=" DI
    COMPUTE D34 = F3 * 1000 - 299.9999999999999888977697537484
    DISPLAY "SCALED=" D34
    COMPUTE D34 = FT * 1.0E+18 - 888.1784197001252323389053344726
    DISPLAY "TIE=" D34
    COMPUTE G = F1
    DISPLAY "FLOAT=" G
    COMPUTE G = F1 + 0
    DISPLAY "FLOAT+0=" G
    COMPUTE G ROUNDED = F1
    DISPLAY "FLOATRND=" G
    COMPUTE G = FH
    DISPLAY "HALF=" G
    EVALUATE TRUE
        WHEN F1 = 0.1 DISPLAY "REL=EQUAL"
        WHEN F1 > 0.1 DISPLAY "REL=GREATER"
        WHEN OTHER DISPLAY "REL=LESS"
    END-EVALUATE
    GOBACK.
END PROGRAM PB1606A.
*>--- test
*> id: pb1606_float_item_intermediate_even
*> rules: [GR-8.8.1.5.2-1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB1606 - ISO 8.8.1.5.2 rule 1: a float operand whose value "cannot be expressed exactly in an SDIDI" is
      *> "rounded according to the rules in 11.9.11, INTERMEDIATE ROUNDING clause"; 11.9.11.2 rule 3 c): with
      *> NEAREST-EVEN a tie goes to the value whose rightmost digit is even. WiseOwl COBOL converts a floating-point
      *> data item by its exact binary value (docs/CONFORMANCE.md, section 3), so the mode decides the 34th digit.
      *>
      *> HAND-DERIVED (exact rational arithmetic): FT is 2**-50 = 8.8817841970012523233890533447265625E-16 exactly - 35
      *> digits, the 35th a 5: an exact TIE at the 34th digit, whose kept digit 2 is EVEN, so NEAREST-EVEN keeps it,
      *> 8.881784197001252323389053344726562E-16 (NEAREST-AWAY-FROM-ZERO would round up to ...563). Times 1.0E+18 that
      *> is 888.1784197001252323389053344726562; less the 31-digit literal 888.1784197001252323389053344726 it is
      *> .0000000000000000000000000000562.
      *> FU is 3 * 2**-48 = 1.0658141036401502788066864013671875E-14 exactly - again a tie at the 34th digit, whose kept
      *> digit 7 is ODD, so NEAREST-EVEN rounds up, 1.065814103640150278806686401367188E-14. Times 1.0E+17 that is
      *> 1065.814103640150278806686401367188; less the literal 1065.814103640150278806686401367 it is
      *> .0000000000000000000000000001880.
      *> Each leg can fail on its own: the first if the tie is taken away from zero, the second if it is truncated.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606E.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL
    INTERMEDIATE ROUNDING IS NEAREST-EVEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FT   USAGE FLOAT-LONG VALUE 8.8817841970012523233890533447265625E-16.
01 FU   USAGE FLOAT-LONG VALUE 1.0658141036401502788066864013671875E-14.
01 R    PIC V9(31).
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FT * 1.0E+18 - 888.1784197001252323389053344726
    DISPLAY "EVEN-KEPT=" R
    COMPUTE R = FU * 1.0E+17 - 1065.814103640150278806686401367
    DISPLAY "EVEN-ODD=" R
    GOBACK.
END PROGRAM PB1606E.
*>--- test
*> id: pb1606_float_item_intermediate_prohibited
*> rules: [GR-8.8.1.5.2-1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB1606 - ISO 8.8.1.5.2 rule 1: a float operand whose value "cannot be expressed exactly in an SDIDI" is
      *> "rounded according to the rules in 11.9.11, INTERMEDIATE ROUNDING clause"; 11.9.11.2 rule 3 d): "If the
      *> PROHIBITED phrase is specified and an intermediate value cannot be represented exactly in SDIDI form, the
      *> EC-SIZE-TRUNCATION exception condition is set to exist and the results of the operation are undefined." The
      *> size error condition (14.7.5) exists, so ON SIZE ERROR takes its branch and the receiver keeps its value.
      *> WiseOwl COBOL converts a floating-point data item by its exact binary value (docs/CONFORMANCE.md, section 3).
      *>
      *> HAND-DERIVED: the double nearest 0.1 is 0.1000000000000000055511151231257827021181583404541015625 - 55
      *> significant digits, so it CANNOT be expressed exactly in the 34 digits of an SDIDI: the lone operand, the
      *> operand beside an operator and the ADD ... GIVING operand each take the size error condition. 0.5 is exactly representable (one digit): no condition, and .5 is stored. 2**-50
      *> (8.8817841970012523233890533447265625E-16, 35 digits) is one digit too many: the condition again.
      *> Each leg can fail on its own: a conversion through the shortest decimal image would call 0.1 exact.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606P.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL
    INTERMEDIATE ROUNDING IS PROHIBITED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F1   USAGE FLOAT-LONG VALUE 0.1.
01 FH   USAGE FLOAT-LONG VALUE 0.5.
01 FT   USAGE FLOAT-LONG VALUE 8.8817841970012523233890533447265625E-16.
01 D19  PIC V9(19) VALUE 0.7.
PROCEDURE DIVISION.
MAIN.
    COMPUTE D19 = F1
        ON SIZE ERROR DISPLAY "LONE=SIZE-ERROR"
        NOT ON SIZE ERROR DISPLAY "LONE=OK"
    END-COMPUTE
    COMPUTE D19 = F1 + 0
        ON SIZE ERROR DISPLAY "PLUS0=SIZE-ERROR"
        NOT ON SIZE ERROR DISPLAY "PLUS0=OK"
    END-COMPUTE
    ADD F1 TO 0 GIVING D19
        ON SIZE ERROR DISPLAY "GIVING=SIZE-ERROR"
        NOT ON SIZE ERROR DISPLAY "GIVING=OK"
    END-ADD
    COMPUTE D19 = FT
        ON SIZE ERROR DISPLAY "TIE=SIZE-ERROR"
        NOT ON SIZE ERROR DISPLAY "TIE=OK"
    END-COMPUTE
    DISPLAY "UNCHANGED=" D19
    COMPUTE D19 = FH
        ON SIZE ERROR DISPLAY "HALF=SIZE-ERROR"
        NOT ON SIZE ERROR DISPLAY "HALF=OK"
    END-COMPUTE
    DISPLAY "STORED=" D19
    GOBACK.
END PROGRAM PB1606P.
*>--- test
*> id: pb1606_float_item_intermediate_truncation
*> rules: [GR-8.8.1.5.2-1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB1606 - ISO 8.8.1.5.2 rule 1: a float operand whose value "cannot be expressed exactly in an SDIDI" is
      *> "rounded according to the rules in 11.9.11, INTERMEDIATE ROUNDING clause"; 11.9.11.2 rule 3 e): with
      *> TRUNCATION the value is rounded to the nearest value nearer to zero. WiseOwl COBOL converts a floating-point
      *> data item by its exact binary value (docs/CONFORMANCE.md, section 3), so the mode decides the 34th digit.
      *>
      *> HAND-DERIVED (exact rational arithmetic): F3 is the double nearest 0.3, 0.299999999999999988897769753748434595763...;
      *> truncated to 34 digits 0.2999999999999999888977697537484345 (NEAREST-AWAY would be ...346). Times 1000 that is
      *> 299.9999999999999888977697537484345; less the 31-digit literal 299.9999999999999888977697537484 it is
      *> .0000000000000000000000000000345.
      *> FU is 3 * 2**-48 = 1.0658141036401502788066864013671875E-14 exactly (35 digits): truncated to 34,
      *> 1.065814103640150278806686401367187E-14 (a tie rounded away or to even would be ...188). Times 1.0E+17 that is
      *> 1065.814103640150278806686401367187; less the literal 1065.814103640150278806686401367 it is
      *> .0000000000000000000000000001870.
      *> Each leg can fail on its own: a conversion that rounds the 34th digit gives ...346 and ...188.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1606T.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL
    INTERMEDIATE ROUNDING IS TRUNCATION.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F3   USAGE FLOAT-LONG VALUE 0.3.
01 FU   USAGE FLOAT-LONG VALUE 1.0658141036401502788066864013671875E-14.
01 R    PIC V9(31).
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = F3 * 1000 - 299.9999999999999888977697537484
    DISPLAY "TRUNC-0.3=" R
    COMPUTE R = FU * 1.0E+17 - 1065.814103640150278806686401367
    DISPLAY "TRUNC-TIE=" R
    GOBACK.
END PROGRAM PB1606T.
*>--- test
*> id: pb5575-rt-std-arith-prohibited-exact-32-digits
*> rules: [GR-8.8.1.5.2-1]
*> accept: [2014]
*> portable: unverified
*>---
*> kb/Work PB5575 review finding R2-1. Under INTERMEDIATE ROUNDING IS PROHIBITED (§2014:8.8.1.3.1.3.3) no 31-digit rounding
*> situation exists, and a standard intermediate data item holds 32 digits: B + C is 1.0000000000000000000000000000005
*> (32 digits), EXACT, so it is no size error. The relation B + C > B is true, and the store into PIC 9V9(30) without
*> ROUNDED truncates it to 1.000000000000000000000000000000 with no size error.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5575P.
OPTIONS.
    ARITHMETIC IS STANDARD
    INTERMEDIATE ROUNDING IS PROHIBITED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 9V9(30) VALUE 1.
01 C PIC V9(31) VALUE .0000000000000000000000000000005.
01 R PIC 9V9(30) VALUE 0.
01 F PIC X VALUE "N".
PROCEDURE DIVISION.
    COMPUTE R = B + C ON SIZE ERROR MOVE "Y" TO F END-COMPUTE.
    DISPLAY "R=" R " SIZE=" F.
    IF B + C > B DISPLAY "GT" ELSE DISPLAY "NOT-GT" END-IF.
    GOBACK.
END PROGRAM PB5575P.
*>--- test
*> id: v56_reldec_float_sdidi
*> rules: [GR-8.8.1.5.2-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> V56 (CONFORMANCE-FIX-QUEUE): under OPTIONS ARITHMETIC IS STANDARD-DECIMAL a numeric comparison converts
      *> EACH operand to a standard-decimal intermediate (SDIDI, decimal128) and compares decimally (ISO §2023:8.8.4.2.4:
      *> "the comparison is performed as if each operand ... had been converted to that form"). A float lifts via the
      *> §2023:8.8.1.5.1 float->SDIDI conversion; a fixed operand lifts EXACTLY, preserving decimal precision beyond
      *> binary64. F=1.0 (COMP-2) vs D=1.00000000000000001 (18 exact significant digits) compare UNEQUAL (NE).
      *> Pre-fix the relational path took the native IEEE branch unconditionally, rounding the 18-digit D to double
      *> (1.0), so `F = D` wrongly compared 1.0 == 1.0 and printed EQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V56.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE COMP-2.
       01 D PIC 9V9(17) VALUE 1.00000000000000001.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO F
           IF F = D
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           GOBACK.
END PROGRAM V56.
*>--- test
*> id: pb145_round_prohib
*> rules: [GR-8.8.1.5.2-1, GR-8.8.1.5.2-2]
*> accept: [2023]
*> portable: unverified
*>---
      >>TURN EC-SIZE-TRUNCATION EC-SIZE-UNDERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB145RP.
      *> kb/Work PB145 - INTERMEDIATE ROUNDING IS PROHIBITED: an inexact
      *> 34-digit reduction raises 11.9.11.2 r3d's EC-SIZE-TRUNCATION,
      *> while a BELOW-RANGE landing is 8.8.1.5.2 r2's too-small condition
      *> and keeps its own name EC-SIZE-UNDERFLOW (the old Clamp path
      *> named it TRUNCATION - two names for one physical condition).
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01 Q PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = 2.000000000000000000000000000000005E+33 / 2
               - 1.0E+33
               ON SIZE ERROR DISPLAY "TIE=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           COMPUTE Q = (1.5E-6000 / 1.0E+176) * 1.0E+6144 * 1.0E+32
               ON SIZE ERROR DISPLAY "SUB=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           GOBACK.
END PROGRAM PB145RP.
*>--- test
*> id: pb75_sdidi_overflow_outside_arithmetic
*> rules: [GR-8.8.1.5.2-2, GR-14.6.13.1.3-4, GR-14.6.13.1.3-5, GR-14.7.5-2, GR-14.7.5-7, GR-14.7.5-L3.3, DOC-A.1-70]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB75 - a size error raised OUTSIDE an arithmetic statement is the fatal exception condition 14.7.5's
      *> no-phrase rules name, not a raw CLR crash. 14.7.5: the size error condition "may occur as a result of ...
      *> the evaluation of an arithmetic expression", and with no SIZE ERROR phrase EC-SIZE-OVERFLOW "is set to
      *> exist, and processing proceeds as specified in 14.6.13.1.3": #5 - a USE declarative for the condition runs
      *> (RESUME AT NEXT STATEMENT continues after the offending statement - 14.9.33.4 GR2a3: "the lowest level
      *> statement, not the containing statement", NOTE 1: after the END-IF even though neither branch ran); #4 - an
      *> enclosing exception-checking PERFORM's WHEN handler runs (its RESUME AT NEXT STATEMENT likewise; without one
      *> the run unit terminates abnormally after the handler); and an arithmetic statement's own ON SIZE ERROR
      *> phrase still takes precedence (#1). ONE dispatch per raise: the PERFORM's own guard lets the condition its
      *> inner statement already dispatched pass (before this landing every enclosing statement re-dispatched it -
      *> the USE declarative ran twice for one raise inside a PERFORM). Under STANDARD-DECIMAL 10 ** 100000 exceeds decimal128 (8.8.1.5.2 r2) in a CONDITION, a FUNCTION
      *> ARGUMENT, and a MOVE sender - each used to die with an unhandled CobolSizeError, exit 127.
      *> (With checking OFF the same raise reaches the run-unit boundary and terminates loudly, exit 1 -
      *> 14.6.13.1.3 #8, the implementor's documented choice; pinned by SdidiOverflowDispositionTests.)
      >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB75SDOVF.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "R1".
           IF 10 ** 100000 > 5 DISPLAY "GT" ELSE DISPLAY "LE" END-IF.
           DISPLAY "R2".
           DISPLAY "V=" FUNCTION ABS(10 ** 100000).
           DISPLAY "R3".
           MOVE FUNCTION INTEGER-PART(10 ** 100000) TO WS-X.
           DISPLAY "R4 X=" WS-X.
           PERFORM
               IF 10 ** 100000 > 5 DISPLAY "GT2" END-IF
           WHEN EC-SIZE-OVERFLOW
               DISPLAY "WHEN=" FUNCTION EXCEPTION-STATUS
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           DISPLAY "R5".
           COMPUTE WS-X = 10 ** 100000
               ON SIZE ERROR DISPLAY "PHRASE=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "NOSIZE"
           END-COMPUTE.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB75SDOVF.
*>--- test
*> id: pb145_pow_range
*> rules: [GR-8.8.1.5.2-2, GR-8.8.1.5.4-2, GR-8.8.1.5.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      >>TURN EC-SIZE-UNDERFLOW EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB145PR.
      *> kb/Work PB145 - CobolDec.Pow's dispositions, each derived from
      *> 8.8.1.5.4 r2/r3 + 8.8.1.5.2 r2: a near-unit base past the loop
      *> bound COMPUTES (1.00001**1000000 = e^9.99995 ~ 22025.36 - the old
      *> escape raised a spurious size error); (-1) to an even exponent
      *> past the long range is +1 in BOTH exponent signs (the old code
      *> took the parity of the SATURATED long - always odd); an SDIDI
      *> base outside binary64 does not collapse (1.0E-400**0.5 = 1.0E-200
      *> exactly; 2.0E+400**0.5 ~ 1.4142E+200); and the two out-of-range
      *> directions carry their OWN names - 0.5**600000 is TOO SMALL
      *> (EC-SIZE-UNDERFLOW, was OVERFLOW), 2**600000 too large.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9 VALUE -1.
       01 N PIC 9(21) VALUE 100000000000000000000.
       01 NN PIC S9(21) VALUE -100000000000000000000.
       01 R1 PIC 9(5).9(2).
       01 R2 PIC S9 SIGN LEADING SEPARATE.
       01 T1 PIC 9.9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R1 = 1.00001 ** 1000000
           DISPLAY "NEARONE=" R1
           COMPUTE R2 = B ** N
           DISPLAY "EVENPOS=" R2
           COMPUTE R2 = B ** NN
           DISPLAY "EVENNEG=" R2
           COMPUTE T1 = (1.0E-400 ** 0.5) * 1.0E+200
           DISPLAY "TINY=" T1
           COMPUTE T1 = (2.0E+400 ** 0.5) / 1.0E+200
           DISPLAY "HUGE=" T1
           COMPUTE R2 = 0.5 ** 600000
               ON SIZE ERROR DISPLAY "UNDER=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           COMPUTE R2 = 2 ** 600000
               ON SIZE ERROR DISPLAY "OVER=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
      *> ...and a NEGATIVE out-of-range exponent takes its name from r3's own expression, not from where
      *> the final value lands (kb/Work PB266).  r3 makes 2 ** -600000 the evaluation of
      *> 1 / (2 ** 600000), and THAT inner power is the operation whose value leaves the range - upward.
      *> 8.8.1.5.2 r2 names the condition of the operation that meets it, and 8.8.1.5.2 requires the
      *> exception conditions encountered to be those the mandated evaluation encounters.  Before the r3
      *> hoist these two lines answered the other way round: the sign rode inside the exp argument, so
      *> 2 ** -600000 said UNDERFLOW and 0.5 ** -600000 said OVERFLOW.
           COMPUTE R2 = 2 ** -600000
               ON SIZE ERROR DISPLAY "R3OVER=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           COMPUTE R2 = 0.5 ** -600000
               ON SIZE ERROR DISPLAY "R3UNDR=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
      *> An exponent past the LONG range is the written exponent, never the clamped loop-bound probe
      *> (kb/Work PB267).  1.0E+25 x ln(1.0000000000000001) = 1E+9 and x ln(0.9999999999999999) = -1E+9,
      *> both far outside the decimal128 exponent range - so these are r2's two names.  With the clamped
      *> probe the development computed b ** 9223372036854775807 instead: 3.68E+400 (a SIZE ERROR by
      *> receiver capacity, under a DIFFERENT name) and 2.71E-401 (a SILENT zero, no condition at all).
           COMPUTE R2 = 1.0000000000000001 ** 1.0E+25
               ON SIZE ERROR DISPLAY "SATOVR=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           COMPUTE R2 = 0.9999999999999999 ** 1.0E+25
               ON SIZE ERROR DISPLAY "SATUND=" FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           GOBACK.
END PROGRAM PB145PR.
*>--- test
*> id: pb74_sdidi_intermediate_prohibited_ec
*> rules: [GR-8.8.1.5.2-3, GR-14.7.5-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB74 (sweep) - INTERMEDIATE ROUNDING IS PROHIBITED under STANDARD-DECIMAL: 11.9.11.2 r3d - "If the
      *> PROHIBITED phrase is specified and an intermediate value cannot be represented exactly in SDIDI
      *> form, the EC-SIZE-TRUNCATION exception condition is set to exist and the results of the operation
      *> are undefined." 2 / 3 is inexact in 34 digits; the raise carried the default EC-SIZE-OVERFLOW name, so
      *> an EXCEPTION-STATUS (or a level-3 USE / PERFORM WHEN selection) saw the wrong condition. Control: an
      *> exact intermediate (2 / 4) takes NOT ON SIZE ERROR.
      >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB74SDINTPROH.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9V9 VALUE 4.
       PROCEDURE DIVISION.
           COMPUTE WS-X = 2 / 3
               ON SIZE ERROR DISPLAY "INEXACT=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "INEXACT=NOSE"
           END-COMPUTE.
           DISPLAY "X=" WS-X.
           COMPUTE WS-X = 2 / 4
               ON SIZE ERROR DISPLAY "EXACT=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "EXACT=NOSE X=" WS-X
           END-COMPUTE.
           GOBACK.
       END PROGRAM PB74SDINTPROH.
