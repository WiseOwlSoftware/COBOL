      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4092_size_checking_is_per_name
      *> rules: [GR-14.7.5-3, GR-14.7.5-4, GR-7.3.25.4-6, DOC-A.1-179, DOC-A.1-70]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> PB4092 and PB4093 - checking for ONE EC-SIZE name is checking
      *> for that name, never for the family.
      *>
      *> ISO 14.6.13.1.1: "If checking for an exception condition is
      *> enabled and an exception status indicator is set as a result
      *> of an exception detected during the execution of a statement,
      *> the associated exception condition is raised", and its NOTE 3:
      *> "An exception condition is set to exist only if checking for
      *> that condition is enabled". 14.7.5 no-phrase rule 3 names
      *> EC-SIZE-OVERFLOW and EC-SIZE-UNDERFLOW for an intermediate
      *> past its range, rule 4 EC-SIZE-TRUNCATION for a result further
      *> from zero than its resultant identifier permits, and rule 2
      *> EC-SIZE-ZERO-DIVIDE. A condition whose checking is not enabled
      *> takes 14.6.13.1.3 item 8's not-enabled disposition, which
      *> CONFORMANCE.md DOC-A.1-70 documents: execution continues, the
      *> resultant identifier receives the LOW-ORDER digits of a result
      *> it cannot hold, and a binary64 intermediate outside its range
      *> is the IEEE value (DOC-A.1-179).
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THAT RULE. WS-D = 1.0E200
      *> so WS-D x WS-D leaves the binary64 intermediate upward (IEEE
      *> +Infinity, which is > 0); WS-T = 1.0E-200 so WS-T x WS-T is a
      *> nonzero value that rounds to zero (IEEE 0, not > 0). WS-A x WS-A
      *> = 10000 does not fit WS-C PIC 999: its low-order digits are 000.
      *> WS-C starts every step at 007 so an unchanged receiver shows.
      *>   STEP 1 TRUNCATION on:  IF WS-D * WS-D > 0 raises nothing (the
      *>          overflow is not enabled): T
      *>   STEP 2 TRUNCATION on:  COMPUTE raises EC-SIZE-TRUNCATION, the
      *>          receiver is not stored: 007
      *>   STEP 3 OVERFLOW on:    the same COMPUTE raises nothing and
      *>          stores the low-order digits: 000
      *>   STEP 4 OVERFLOW on:    IF WS-D * WS-D > 0 raises
      *>          EC-SIZE-OVERFLOW, the declarative resumes after the IF
      *>   STEP 5 UNDERFLOW on:   IF WS-D * WS-D > 0: T, nothing raised
      *>   STEP 6 UNDERFLOW on:   IF WS-T * WS-T > 0 raises
      *>          EC-SIZE-UNDERFLOW
      *>   STEP 7 OVERFLOW on:    IF WS-T * WS-T > 0 raises nothing: F
      *>   STEP 8 ZERO-DIVIDE on: the truncating COMPUTE: 000, no raise
      *>   STEP 9 ZERO-DIVIDE on: COMPUTE WS-C = WS-A / WS-Z raises
      *>          EC-SIZE-ZERO-DIVIDE, the receiver is not stored: 007
      *>   STEP 10 EXPONENTIATION on: the truncating COMPUTE: 000
      *>   STEP 11 the EC-SIZE family on: the COMPUTE raises
      *>          EC-SIZE-TRUNCATION: 007
      *>   STEP 12 the EC-SIZE family on: IF WS-D * WS-D > 0 raises
      *>          EC-SIZE-OVERFLOW
      *> The leg fails if a raise appears at a step whose name is not
      *> enabled (the family-wide checked kernels raised OVERFLOW at
      *> step 1), or if a receiver at steps 3, 8 and 10 keeps 007 (the
      *> family-wide Try store left it unchanged). The declarative
      *> RESUMEs at the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4092PN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-D      COMP-2    VALUE 1.0E200.
       01  WS-T      COMP-2    VALUE 1.0E-200.
       01  WS-A      PIC 999   VALUE 100.
       01  WS-Z      PIC 999   VALUE 0.
       01  WS-C      PIC 999   VALUE 7.
       01  WS-STEP   PIC 99    VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
               " AT STEP " WS-STEP.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           MOVE 1 TO WS-STEP.
           IF WS-D * WS-D > 0 DISPLAY "T" ELSE DISPLAY "F".
           MOVE 2 TO WS-STEP.
           MOVE 7 TO WS-C.
           COMPUTE WS-C = WS-A * WS-A.
           DISPLAY "C=" WS-C.
       >>TURN EC-SIZE-TRUNCATION CHECKING OFF
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
           MOVE 3 TO WS-STEP.
           MOVE 7 TO WS-C.
           COMPUTE WS-C = WS-A * WS-A.
           DISPLAY "C=" WS-C.
           MOVE 4 TO WS-STEP.
           IF WS-D * WS-D > 0 DISPLAY "T" ELSE DISPLAY "F".
           MOVE 7 TO WS-STEP.
           IF WS-T * WS-T > 0 DISPLAY "T" ELSE DISPLAY "F".
       >>TURN EC-SIZE-OVERFLOW CHECKING OFF
       >>TURN EC-SIZE-UNDERFLOW CHECKING ON
           MOVE 5 TO WS-STEP.
           IF WS-D * WS-D > 0 DISPLAY "T" ELSE DISPLAY "F".
           MOVE 6 TO WS-STEP.
           IF WS-T * WS-T > 0 DISPLAY "T" ELSE DISPLAY "F".
       >>TURN EC-SIZE-UNDERFLOW CHECKING OFF
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
           MOVE 8 TO WS-STEP.
           MOVE 7 TO WS-C.
           COMPUTE WS-C = WS-A * WS-A.
           DISPLAY "C=" WS-C.
           MOVE 9 TO WS-STEP.
           MOVE 7 TO WS-C.
           COMPUTE WS-C = WS-A / WS-Z.
           DISPLAY "C=" WS-C.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING OFF
       >>TURN EC-SIZE-EXPONENTIATION CHECKING ON
           MOVE 10 TO WS-STEP.
           MOVE 7 TO WS-C.
           COMPUTE WS-C = WS-A * WS-A.
           DISPLAY "C=" WS-C.
       >>TURN EC-SIZE-EXPONENTIATION CHECKING OFF
       >>TURN EC-SIZE CHECKING ON
           MOVE 11 TO WS-STEP.
           MOVE 7 TO WS-C.
           COMPUTE WS-C = WS-A * WS-A.
           DISPLAY "C=" WS-C.
           MOVE 12 TO WS-STEP.
           IF WS-D * WS-D > 0 DISPLAY "T" ELSE DISPLAY "F".
       >>TURN EC-SIZE CHECKING OFF
           STOP RUN.
      *>--- test
      *> id: pb639_store_landing_low_order_digits_2023
      *> rules: [GR-14.7.5-3, GR-14.7.5-L3.4]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> PB639 - the INLINE arithmetic / MOVE store aligned the value to
      *> the receiver's scale with the WRAPPING CobolNum.Rescale, so a
      *> widening past the Int128 carrier wrapped modulo 2^128 BEFORE
      *> the receiver's own capacity rule ran.
      *>
      *> ISO 14.7.5 case 3: "if, after radix point alignment and any
      *> applicable rounding specifications, the result of an arithmetic
      *> statement is further from zero than permitted for the
      *> associated resultant data item" - the size error condition
      *> exists. With NO SIZE ERROR phrase and EC-SIZE checking off, no-
      *> phrase rule 4 sets EC-SIZE-TRUNCATION and 14.6.13.1.3 item 8
      *> hands the disposition to the implementor; CONFORMANCE.md
      *> DOC-A.1-70 documents it as "execution continues and the
      *> resultant identifier receives the LOW-ORDER digits of the
      *> result aligned at its scale". A MOVE lands the same digits
      *> under 14.6.8.2 r4 - "the data is aligned by decimal point and
      *> is transferred to the receiving digits with zero fill or
      *> truncation on either end". WITH the phrase, storing rule 2
      *> leaves that receiver UNCHANGED.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE SPEC, never read off
      *> a run:
      *>
      *> NOPH / MOVE / EDIT / ROUND: 10**30 (31 digits - 8.3.3.3.2
      *> permits 1 through 31) aligned at scale 9 is 10**39; the
      *> receiver's 18 digit positions keep its LOW-ORDER 18, all of
      *> which are zero, so all four print +000000000.000000000. They
      *> MUST print the same characters: the no-phrase arithmetic store
      *> and the MOVE are one determination, and the numeric-edited
      *> receiver is that store with an edit applied. Pre-fix all four
      *> printed the low digits of 10**39 taken modulo 2^128 - the value
      *> -123822295.304634368.
      *>
      *> CMP5: a BinaryCapacity receiver's low-order digits are the
      *> CONTAINER's two's-complement residue, never a decimal cap:
      *> 10**39 mod 2**64 = 6873995514006732800, i.e.
      *> +6873995514.006732800 at scale 9. This row PINS the arm that
      *> must NOT change when the decimal arm does.
      *>
      *> FIT: 123.456 fits the receiver exactly, so the landing is not a
      *> blanket zero.
      *>
      *> SIZE / ECST: 340282366920938463463374607432 is ceil(2**128 /
      *> 10**9), so aligning it at scale 9 gives a 39-digit value -
      *> further from zero than PIC S9(9)V9(9) permits - and the phrase
      *> fires with WS unchanged at 7 (storing rule 2). THIS ROW IS THE
      *> DISCRIMINATOR FOR THE CHECKED ARM: the same alignment WRAPPED
      *> is 340282366920938463463374607432 * 10**9 - 2**128 = 231788544,
      *> i.e. +0.231788544, which sits comfortably inside the capacity -
      *> so the pre-fix compiler ran NOT ON SIZE ERROR and overwrote WS
      *> with it. ECST re-runs it under >>TURN EC-SIZE CHECKING ON:
      *> 14.7.5 says the phrase processes the condition and no-phrase
      *> rule 4 names it, so EXCEPTION-STATUS reports EC-SIZE-
      *> TRUNCATION.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB639STORE23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WC    PIC S9(9)V9(9) VALUE 7.
       01 WM    PIC S9(9)V9(9) VALUE 7.
       01 WR    PIC S9(9)V9(9) VALUE 7.
       01 WF    PIC S9(9)V9(9) VALUE 7.
       01 WS    PIC S9(9)V9(9) VALUE 7.
       01 WB    PIC S9(9)V9(9) COMP-5 VALUE 7.
       01 WZ    PIC Z(8)9.9(9) VALUE ZERO.
       01 SHOW  PIC +9(9).9(9).
       01 SHOWB PIC +9(10).9(9).
       PROCEDURE DIVISION.
           COMPUTE WC = 1000000000000000000000000000000.
           MOVE WC TO SHOW.
           DISPLAY "NOPH=" SHOW.
           MOVE 1000000000000000000000000000000 TO WM.
           MOVE WM TO SHOW.
           DISPLAY "MOVE=" SHOW.
           COMPUTE WZ = 1000000000000000000000000000000.
           DISPLAY "EDIT=" WZ.
           COMPUTE WR ROUNDED = 1000000000000000000000000000000.
           MOVE WR TO SHOW.
           DISPLAY "ROUND=" SHOW.
           COMPUTE WB = 1000000000000000000000000000000.
           MOVE WB TO SHOWB.
           DISPLAY "CMP5=" SHOWB.
           COMPUTE WF = 123.456.
           MOVE WF TO SHOW.
           DISPLAY "FIT=" SHOW.
           COMPUTE WS = 340282366920938463463374607432
               ON SIZE ERROR
                   MOVE WS TO SHOW
                   DISPLAY "SIZE=SE " SHOW
               NOT ON SIZE ERROR
                   MOVE WS TO SHOW
                   DISPLAY "SIZE=NOSE " SHOW
           END-COMPUTE.
       >>TURN EC-SIZE CHECKING ON
           COMPUTE WS = 340282366920938463463374607432
               ON SIZE ERROR DISPLAY "ECST=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "ECST=NOSE"
           END-COMPUTE.
       >>TURN EC-SIZE CHECKING OFF
           STOP RUN.
       END PROGRAM PB639STORE23.
      *>--- test
      *> id: pb4093_truncation_not_enabled_stores_low_order_digits
      *> rules: [GR-14.7.5-4, GR-14.6.13.1.3-8, GR-7.3.25.4-6, DOC-A.1-70]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> PB4093 - a result further from zero than its resultant
      *> identifier permits, while checking for EC-SIZE-TRUNCATION is
      *> NOT enabled, is stored as its low-order digits, whatever other
      *> EC-SIZE name is enabled.
      *>
      *> ISO 14.7.5 no-phrase rule 4: "if the result of the arithmetic
      *> statement is a value further from zero than permitted for the
      *> associated resultant data item, the EC-SIZE-TRUNCATION
      *> exception condition is set to exist". 14.6.13.1.1 NOTE 3: "An
      *> exception condition is set to exist only if checking for that
      *> condition is enabled" - so with EC-SIZE-OVERFLOW (or
      *> EC-SIZE-ZERO-DIVIDE) enabled alone the statement has no phrase
      *> and no enabled condition to take, and 14.6.13.1.3 item 8's
      *> not-enabled disposition applies, which CONFORMANCE.md
      *> DOC-A.1-70 documents: execution continues and the resultant
      *> identifier receives the LOW-ORDER digits of the result aligned
      *> at its scale. With EC-SIZE-TRUNCATION enabled the condition is
      *> raised, 14.6.13.1.3 processes it, and the statement does not
      *> store (the control block).
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THAT RULE. WS-A = WS-B =
      *> 999, so WS-A x WS-B = 998001.
      *>   a  MULTIPLY GIVING PIC 999:  low three digits  001
      *>   b  ADD WS-A WS-A TO WS-C (007): 7 + 1998 = 2005 -> 005
      *>   c  COMPUTE into PIC 99 COMP-3: low two digits  01
      *>   d  COMPUTE into PIC ZZ9: low three digits 001, edited "  1"
      *>   e  COMPUTE into PIC 999 and PIC 99 (two receivers): 001 and 01
      *>   f  DIVIDE WS-F1 BY WS-F2 GIVING WS-V REMAINDER WS-R, WS-F1 the
      *>      binary64 value 2 ** 130 = 1361129467683753853853498429727
      *>      072845824 (exact in binary64; a floating-point literal
      *>      carries at most 36 digits, so it is computed), WS-F2 1:
      *>      the quotient is
      *>      that integer, past PIC 999, so its low three digits 824
      *>      (the REMAINDER statement's subsidiary quotient is formed on
      *>      the same binary64 value and meets the same not-enabled
      *>      disposition, never the checked landing)
      *> Steps 1-5 and 16 enable EC-SIZE-OVERFLOW alone, steps 6-10
      *> EC-SIZE-ZERO-DIVIDE alone: the same values, nothing raised.
      *> Steps 11-15 and 17 enable EC-SIZE-TRUNCATION: each statement
      *> raises it, the declarative resumes at the next statement, and
      *> every receiver keeps the 007 / 07 / "  7" it held.
      *> The leg fails if a receiver at steps 1-10 keeps its old value
      *> (the family-wide Try store left it unchanged as if a SIZE
      *> ERROR phrase had run) or if a raise appears at those steps.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4093LO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A      PIC 999        VALUE 999.
       01  WS-B      PIC 999        VALUE 999.
       01  WS-C      PIC 999        VALUE 7.
       01  WS-P      PIC 99 COMP-3  VALUE 7.
       01  WS-E      PIC ZZ9.
       01  WS-Q      PIC 99         VALUE 7.
       01  WS-V      PIC 999        VALUE 7.
       01  WS-R      PIC 999        VALUE 7.
       01  WS-F1     COMP-2         VALUE 0.
       01  WS-F2     COMP-2         VALUE 1.
       01  WS-F3     COMP-2         VALUE 2.
       01  WS-STEP   PIC 99         VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
               " AT STEP " WS-STEP.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           COMPUTE WS-F1 = WS-F3 ** 130.
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
           MOVE 1 TO WS-STEP.
           MOVE 7 TO WS-C.
           MULTIPLY WS-A BY WS-B GIVING WS-C.
           DISPLAY "C=" WS-C.
           MOVE 2 TO WS-STEP.
           MOVE 7 TO WS-C.
           ADD WS-A WS-A TO WS-C.
           DISPLAY "C=" WS-C.
           MOVE 3 TO WS-STEP.
           MOVE 7 TO WS-P.
           COMPUTE WS-P = WS-A * WS-B.
           DISPLAY "P=" WS-P.
           MOVE 4 TO WS-STEP.
           MOVE 7 TO WS-E.
           COMPUTE WS-E = WS-A * WS-B.
           DISPLAY "E=[" WS-E "]".
           MOVE 5 TO WS-STEP.
           MOVE 7 TO WS-C.
           MOVE 7 TO WS-Q.
           COMPUTE WS-C WS-Q = WS-A * WS-B.
           DISPLAY "C=" WS-C " Q=" WS-Q.
           MOVE 16 TO WS-STEP.
           MOVE 7 TO WS-V.
           DIVIDE WS-F1 BY WS-F2 GIVING WS-V REMAINDER WS-R.
           DISPLAY "V=" WS-V.
       >>TURN EC-SIZE-OVERFLOW CHECKING OFF
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
           MOVE 6 TO WS-STEP.
           MOVE 7 TO WS-C.
           MULTIPLY WS-A BY WS-B GIVING WS-C.
           DISPLAY "C=" WS-C.
           MOVE 7 TO WS-STEP.
           MOVE 7 TO WS-C.
           ADD WS-A WS-A TO WS-C.
           DISPLAY "C=" WS-C.
           MOVE 8 TO WS-STEP.
           MOVE 7 TO WS-P.
           COMPUTE WS-P = WS-A * WS-B.
           DISPLAY "P=" WS-P.
           MOVE 9 TO WS-STEP.
           MOVE 7 TO WS-E.
           COMPUTE WS-E = WS-A * WS-B.
           DISPLAY "E=[" WS-E "]".
           MOVE 10 TO WS-STEP.
           MOVE 7 TO WS-C.
           MOVE 7 TO WS-Q.
           COMPUTE WS-C WS-Q = WS-A * WS-B.
           DISPLAY "C=" WS-C " Q=" WS-Q.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING OFF
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           MOVE 11 TO WS-STEP.
           MOVE 7 TO WS-C.
           MULTIPLY WS-A BY WS-B GIVING WS-C.
           DISPLAY "C=" WS-C.
           MOVE 12 TO WS-STEP.
           MOVE 7 TO WS-C.
           ADD WS-A WS-A TO WS-C.
           DISPLAY "C=" WS-C.
           MOVE 13 TO WS-STEP.
           MOVE 7 TO WS-P.
           COMPUTE WS-P = WS-A * WS-B.
           DISPLAY "P=" WS-P.
           MOVE 14 TO WS-STEP.
           MOVE 7 TO WS-E.
           COMPUTE WS-E = WS-A * WS-B.
           DISPLAY "E=[" WS-E "]".
           MOVE 15 TO WS-STEP.
           MOVE 7 TO WS-C.
           MOVE 7 TO WS-Q.
           COMPUTE WS-C WS-Q = WS-A * WS-B.
           DISPLAY "C=" WS-C " Q=" WS-Q.
           MOVE 17 TO WS-STEP.
           MOVE 7 TO WS-V.
           DIVIDE WS-F1 BY WS-F2 GIVING WS-V REMAINDER WS-R.
           DISPLAY "V=" WS-V.
       >>TURN EC-SIZE-TRUNCATION CHECKING OFF
           STOP RUN.
      *>--- test
      *> id: pb4623_function_overflow_below_2002
      *> rules: [GR-14.7.5-L2.1]
      *> portable: unverified
      *>---
      *> kb/Work PB4623 - the refused twin of
      *> pb4623_function_overflow_alone_and_beside_operator. FUNCTION
      *> EXP10 is a COBOL-2002 introduction, so below 2002 the reference
      *> is refused BY NAME (COBOL1502) and no returned value exists.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4623BLW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R   PIC S9(9) VALUE 7.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION EXP10 (400)
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE
           STOP RUN.
      *>--- test
      *> id: pb1581_binary64_intermediate_range
      *> rules: [GR-14.7.5-L2.1, GR-14.7.5-L3.2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB1581 + PB1147 - the size error condition on the
      *> native binary64 intermediate. An expression with a floating-
      *> point operand evaluates in binary64 (CONFORMANCE.md
      *> DOC-A.1-123), so binary64's range is the intermediate's:
      *>   14.7.5 case 5 "if native arithmetic is in effect and the
      *>   implementor defines that the range of values allowed for the
      *>   intermediate data item is to be checked" (DOC-A.1-179: it is)
      *>   and no-phrase rule 3 names EC-SIZE-OVERFLOW / -UNDERFLOW
      *>   ("farther from zero or nearer to zero than is allowed").
      *>   14.7.5 case 2 "if the divisor in a divide operation or in a
      *>   DIVIDE statement is zero" - EC-SIZE-ZERO-DIVIDE (rule 2),
      *>   whatever the operands' usage.
      *> With the phrase the resultants keep their values (phrase rule
      *> 1); without it, under EC-SIZE checking, the USE declarative
      *> runs (14.6.13.1.3 item 5) and RESUME AT NEXT STATEMENT goes on.
      *> Expected values (binary64 range 4.9E-324 .. 1.8E+308):
      *>   1E300*1E300 = 1E600, 1E300**2 = 1E600: past it (OVERFLOW)
      *>   1E-300*1E-300 = 1E-600, 1E-300/1E300: nonzero, round to 0
      *>   1E308+1E308, -1E308-1E308, 1E300*1E10, SUM(1E308 1E308):
      *>   past it; 1E300*10 = 1E301 and 1E-300/1E10 = 1E-310 (a
      *>   subnormal) are inside it: NOT ON SIZE ERROR.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1581BIN64RNG02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C   USAGE FLOAT-LONG VALUE 1.0E300.
       01 C2  USAGE FLOAT-LONG VALUE 1.0E308.
       01 T   USAGE FLOAT-LONG VALUE 1.0E-300.
       01 FL  USAGE FLOAT-LONG VALUE 5.
       01 FZ  USAGE FLOAT-LONG VALUE 0.
       01 F   USAGE FLOAT-LONG VALUE 7.
       01 A   PIC 9(3) VALUE 7.
       01 TAG PIC X(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-P.
           DISPLAY "  DECLARATIVE " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "C*C" TO TAG
           COMPUTE F = C * C
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           MOVE "C**2" TO TAG
           COMPUTE F = C ** 2
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           MOVE "T*T" TO TAG
           COMPUTE F = T * T
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           MOVE "T/C" TO TAG
           COMPUTE F = T / C
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           MOVE "ADD" TO TAG
           MOVE C2 TO F
           ADD C2 TO F
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-ADD
           MOVE "SUBTRACT" TO TAG
           MOVE -1.0E308 TO F
           SUBTRACT C2 FROM F
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-SUBTRACT
           MOVE "MULTIPLY" TO TAG
           MOVE 1.0E10 TO F
           MULTIPLY C BY F
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-MULTIPLY
           MOVE "SUM" TO TAG
           MOVE 7 TO F
           COMPUTE F = FUNCTION SUM (C2 C2)
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           MOVE "DIVIDE" TO TAG
           DIVIDE FZ INTO F
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-DIVIDE
           MOVE "FL/FZ" TO TAG
           COMPUTE F = FL / FZ
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           COMPUTE A = FL / FZ
               ON SIZE ERROR DISPLAY "A=FL/FZ   SIZE ERROR A=" A " "
                   FUNCTION EXCEPTION-STATUS
           END-COMPUTE
           MOVE "C*10" TO TAG
           COMPUTE F = C * 10
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           MOVE "T/1E10" TO TAG
           COMPUTE F = T / 1.0E10
               ON SIZE ERROR PERFORM SE NOT ON SIZE ERROR PERFORM NS
           END-COMPUTE
           MOVE 7 TO F
           DISPLAY "NO PHRASE C*C"
           COMPUTE F = C * C
           DISPLAY "F=" F
           DISPLAY "IF FL / FZ > 1"
           IF FL / FZ > 1 DISPLAY "  TRUE" ELSE DISPLAY "  FALSE"
           END-IF
           DISPLAY "END"
           STOP RUN.
       SE.
           DISPLAY TAG " SIZE ERROR F=" F " "
               FUNCTION EXCEPTION-STATUS.
       NS.
           DISPLAY TAG " NOT ON SIZE ERROR F=" F.
      *>--- test
      *> id: pb4623_function_overflow_alone_and_beside_operator
      *> rules: [GR-14.7.5-L2.1, GR-14.7.5-L3.2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB4623 - a function's returned value that leaves the
      *> binary64 range is ONE condition whether it is the whole
      *> expression or an operand of an operator. FUNCTION EXP10 (400)
      *> is 1E400, farther from zero than the binary64 intermediate
      *> allows: 14.7.5 case 5 ("if native arithmetic is in effect and
      *> the implementor defines that the range of values allowed for
      *> the intermediate data item is to be checked", DOC-A.1-179: it
      *> is) and no-phrase rule 3 name EC-SIZE-OVERFLOW. FUNCTION EXP10
      *> (-400) is nonzero and nearer to zero than allowed: the same
      *> rules, EC-SIZE-UNDERFLOW. Alone (COMPUTE R = F) and beside an
      *> operator (COMPUTE R = 0 + F) must agree: with the phrase R
      *> keeps its value (phrase rule 1), and under EC-SIZE checking
      *> the USE declarative sees the same name both ways.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4623FNOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R   PIC S9(9) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-P.
           DISPLAY "  DECLARATIVE " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE R = FUNCTION EXP10 (400)
               ON SIZE ERROR DISPLAY "ALONE OVF SIZE ERROR R=" R
           END-COMPUTE
           COMPUTE R = 0 + FUNCTION EXP10 (400)
               ON SIZE ERROR DISPLAY "BESIDE OVF SIZE ERROR R=" R
           END-COMPUTE
           COMPUTE R = FUNCTION EXP10 (-400)
               ON SIZE ERROR DISPLAY "ALONE UNF SIZE ERROR R=" R
           END-COMPUTE
           COMPUTE R = 0 + FUNCTION EXP10 (-400)
               ON SIZE ERROR DISPLAY "BESIDE UNF SIZE ERROR R=" R
           END-COMPUTE
           DISPLAY "NO PHRASE ALONE"
           COMPUTE R = FUNCTION EXP10 (400)
           DISPLAY "R=" R
           DISPLAY "NO PHRASE BESIDE"
           COMPUTE R = 0 + FUNCTION EXP10 (400)
           DISPLAY "R=" R
           STOP RUN.
      *>--- test
      *> id: pb3869_not_size_error_alone
      *> rules: [GR-14.7.5-L2.3, GR-14.7.5-L3.4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> PB3869 (retired) - an arithmetic statement written with ONLY a
      *> NOT ON SIZE ERROR phrase, checking not enabled.
      *>
      *> ISO 14.7.5, the paragraph on a size error condition with no
      *> SIZE ERROR phrase, ends: "and processing proceeds as specified
      *> in 14.6.13.1.3, Fatal exception conditions. If a NOT SIZE ERROR
      *> phrase is specified, it is ignored." 14.6.13.1.3 item 8 then
      *> leaves it to the implementor, checking not being enabled,
      *> "whether or not execution will continue, how it will continue,
      *> and how any receiving operands are affected". ISO does not
      *> decide the receivers, so CLAUDE.md rule 1 follows GnuCOBOL: any
      *> SIZE ERROR or NOT SIZE ERROR phrase keeps a resultant that
      *> would overflow unchanged (cobc typeck.c,
      *> COB_STORE_KEEP_ON_OVERFLOW; GnuCOBOL's one exception, a
      *> COMP-5/COMP-X/COMP-N receiver of a NOT-only statement,
      *> which it stores as if no phrase were written, is
      *> GnuCOBOL's error (the owner, kb/Work PB3989), so WiseOwl
      *> keeps those receivers too), and the CCVS85
      *> programs (NC106A,
      *> NC171A, ...) expect the same. That is CONFORMANCE.md
      *> DOC-A.1-70's determination for this statement: execution
      *> continues, a resultant that meets a size error keeps its value
      *> (the others store as they would have, 14.7.5 rule 2), and the
      *> NOT imperative runs only when no size error condition occurred
      *> (the clause's closing paragraph). The no-phrase rules are 2002
      *> and later (GR-14.7.5-L3.x), so this test starts there.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THAT DETERMINATION, never
      *> read off a run. F is "-" before each statement and "N"
      *> afterwards only if the NOT imperative ran.
      *>
      *> ADD1: 9 + 1 = 10, past PIC 9 (14.7.5 case 3): X keeps 9, F=-.
      *> ADD2: 5 + 1 = 6 fits: X=6 and NOT runs: F=N.
      *> MUL: 42 * 50 = 2100 is past PIC 99: M keeps 42, F=-.
      *> CMP: 40 + 2 = 42 fits, F=N.
      *> CMPR: 99.6 rounded away from zero is 100, past PIC 99: R keeps
      *> 42, F=-.
      *> MULTI: ADD 1 TO A B with A=9, B=1: A's 10 is a size error (A
      *> keeps 9), B stores 2 as it would have without it (14.7.5 rule
      *> 2), and the statement met a size error, so F=-.
      *> SUB: 3 - 5 = -2 into a signed PIC S9 fits: N=-2 and F=N.
      *> REM: 150 / 4 = 37.5, quotient 37 (PIC 99) and remainder 150 -
      *> 37 * 4 = 2 (14.9.12.4 rules 6 and 7): both fit, F=N.
      *> EDIT: 123 is past PIC Z9: E keeps the 5 moved to it, F=-.
      *> CORR: ADD CORRESPONDING is one implied ADD per pair (14.9.2.4
      *> rule 5): P is 9 + 1 = 10, past PIC 9 (P keeps 9), Q is 5 + 1 =
      *> 6 as it would have been alone, and the statement met a size
      *> error: F=-.
      *> SUBS: ADD 1 TO TE(I) with TE(2) = 9 identifies the receiver at
      *> run time and keeps 9 there: TE is 999, F=-.
      *> BOTH: ON and NOT ON SIZE ERROR together: 9 + 1 leaves X=9 and
      *> runs the ON phrase, F=S.
      *> REMOV: 59 / 30 has quotient 1 and remainder 59 - 1 * 30 = 29
      *> (14.9.12.4 rules 6 and 7); 29 is past the PIC 9 remainder, a
      *> size error condition while storing into a resultant (rule 6 c:
      *> "unless storing the value would cause a size error condition"),
      *> so the remainder keeps the 2 the REM row stored, Q=01, and NOT
      *> is skipped, F=-.
      *> RAND: the initial evaluation is done ONCE (14.7.7 rule 4 a), so
      *> the statement consumes exactly one element of the FUNCTION
      *> RANDOM sequence (15.75.3 rule 5: each reference without an
      *> argument returns the next number). Seeded the same, the
      *> NOT-only statement and the phraseless one store the same RR
      *> (PIC 999 holds any RANDOM * 1000) and leave the same next
      *> element: OKAY=Y.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3869NOTONLY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X     PIC 9 VALUE 9.
       01 A     PIC 9 VALUE 9.
       01 B     PIC 9 VALUE 1.
       01 M     PIC 99 VALUE 42.
       01 R     PIC 99 VALUE 42.
       01 N     PIC S9 VALUE 0.
       01 NE    PIC -9.
       01 Q     PIC 99 VALUE 7.
       01 REM   PIC 9 VALUE 0.
       01 E     PIC Z9.
       01 F     PIC X VALUE "-".
       01 G1.
          05 P  PIC 9 VALUE 9.
          05 Q2 PIC 99 VALUE 5.
       01 G2.
          05 P  PIC 9 VALUE 1.
          05 Q2 PIC 99 VALUE 1.
       01 TAB.
          05 TE PIC 9 OCCURS 3 TIMES VALUE 9.
       01 I     PIC 9 VALUE 2.
       01 RR    PIC 999 VALUE 0.
       01 RS    PIC 999 VALUE 0.
       01 RD1   PIC 9V9(8) VALUE 0.
       01 RD2   PIC 9V9(8) VALUE 0.
       01 OKAY  PIC X VALUE "N".
       PROCEDURE DIVISION.
           MOVE "-" TO F.
           ADD 1 TO X NOT ON SIZE ERROR MOVE "N" TO F END-ADD.
           DISPLAY "ADD1 X=" X " F=" F.
           MOVE 5 TO X.
           MOVE "-" TO F.
           ADD 1 TO X NOT ON SIZE ERROR MOVE "N" TO F END-ADD.
           DISPLAY "ADD2 X=" X " F=" F.
           MOVE "-" TO F.
           MULTIPLY 50 BY M NOT ON SIZE ERROR MOVE "N" TO F
           END-MULTIPLY.
           DISPLAY "MUL M=" M " F=" F.
           MOVE "-" TO F.
           COMPUTE R = 40 + 2 NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE.
           DISPLAY "CMP R=" R " F=" F.
           MOVE "-" TO F.
           COMPUTE R ROUNDED = 99.6 NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE.
           DISPLAY "CMPR R=" R " F=" F.
           MOVE "-" TO F.
           ADD 1 TO A B NOT ON SIZE ERROR MOVE "N" TO F END-ADD.
           DISPLAY "MULTI A=" A " B=" B " F=" F.
           MOVE "-" TO F.
           SUBTRACT 5 FROM 3 GIVING N
               NOT ON SIZE ERROR MOVE "N" TO F
           END-SUBTRACT.
           MOVE N TO NE.
           DISPLAY "SUB N=" NE " F=" F.
           MOVE "-" TO F.
           DIVIDE 150 BY 4 GIVING Q REMAINDER REM
               NOT ON SIZE ERROR MOVE "N" TO F
           END-DIVIDE.
           DISPLAY "REM Q=" Q " R=" REM " F=" F.
           MOVE 5 TO E.
           MOVE "-" TO F.
           COMPUTE E = 123 NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE.
           DISPLAY "EDIT E=" E " F=" F.
           MOVE "-" TO F.
           ADD CORRESPONDING G2 TO G1
               NOT ON SIZE ERROR MOVE "N" TO F
           END-ADD.
           DISPLAY "CORR P=" P OF G1 " Q=" Q2 OF G1 " F=" F.
           MOVE "-" TO F.
           ADD 1 TO TE (I) NOT ON SIZE ERROR MOVE "N" TO F END-ADD.
           DISPLAY "SUBS TE=" TE (1) TE (2) TE (3) " F=" F.
           MOVE 9 TO X.
           MOVE "-" TO F.
           ADD 1 TO X ON SIZE ERROR MOVE "S" TO F
               NOT ON SIZE ERROR MOVE "N" TO F
           END-ADD.
           DISPLAY "BOTH X=" X " F=" F.
           MOVE "-" TO F.
           DIVIDE 59 BY 30 GIVING Q REMAINDER REM
               NOT ON SIZE ERROR MOVE "N" TO F
           END-DIVIDE.
           DISPLAY "REMOV Q=" Q " R=" REM " F=" F.
           COMPUTE RD1 = FUNCTION RANDOM (7).
           COMPUTE RR = FUNCTION RANDOM * 1000
               NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE.
           COMPUTE RD1 = FUNCTION RANDOM.
           COMPUTE RD2 = FUNCTION RANDOM (7).
           COMPUTE RS = FUNCTION RANDOM * 1000.
           COMPUTE RD2 = FUNCTION RANDOM.
           IF RR = RS AND RD1 = RD2 MOVE "Y" TO OKAY.
           DISPLAY "RAND OKAY=" OKAY.
           STOP RUN.
       END PROGRAM PB3869NOTONLY.
      *>--- test
      *> id: pb639_store_landing_low_order_digits_2002
      *> rules: [GR-14.7.5-L3.4]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> PB639 - the INLINE arithmetic / MOVE store aligned the value to
      *> the receiver's scale with the WRAPPING CobolNum.Rescale, so a
      *> widening past the Int128 carrier wrapped modulo 2^128 BEFORE
      *> the receiver's own capacity rule ran.
      *>
      *> ISO 14.7.5 case 3: "if, after radix point alignment and any
      *> applicable rounding specifications, the result of an arithmetic
      *> statement is further from zero than permitted for the
      *> associated resultant data item" - the size error condition
      *> exists. With NO SIZE ERROR phrase and EC-SIZE checking off, no-
      *> phrase rule 4 sets EC-SIZE-TRUNCATION and 14.6.13.1.3 item 8
      *> hands the disposition to the implementor; CONFORMANCE.md
      *> DOC-A.1-70 documents it as "execution continues and the
      *> resultant identifier receives the LOW-ORDER digits of the
      *> result aligned at its scale". A MOVE lands the same digits
      *> under 14.6.8.2 r4 - "the data is aligned by decimal point and
      *> is transferred to the receiving digits with zero fill or
      *> truncation on either end". WITH the phrase, storing rule 2
      *> leaves that receiver UNCHANGED.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE SPEC, never read off
      *> a run:
      *>
      *> NOPH / MOVE / EDIT / ROUND: 10**30 (31 digits - 8.3.3.3.2
      *> permits 1 through 31) aligned at scale 9 is 10**39; the
      *> receiver's 18 digit positions keep its LOW-ORDER 18, all of
      *> which are zero, so all four print +000000000.000000000. They
      *> MUST print the same characters: the no-phrase arithmetic store
      *> and the MOVE are one determination, and the numeric-edited
      *> receiver is that store with an edit applied. Pre-fix all four
      *> printed the low digits of 10**39 taken modulo 2^128 - the value
      *> -123822295.304634368.
      *>
      *> CMP5: a BinaryCapacity receiver's low-order digits are the
      *> CONTAINER's two's-complement residue, never a decimal cap:
      *> 10**39 mod 2**64 = 6873995514006732800, i.e.
      *> +6873995514.006732800 at scale 9. This row PINS the arm that
      *> must NOT change when the decimal arm does.
      *>
      *> FIT: 123.456 fits the receiver exactly, so the landing is not a
      *> blanket zero.
      *>
      *> SIZE / ECST: 340282366920938463463374607432 is ceil(2**128 /
      *> 10**9), so aligning it at scale 9 gives a 39-digit value -
      *> further from zero than PIC S9(9)V9(9) permits - and the phrase
      *> fires with WS unchanged at 7 (storing rule 2). THIS ROW IS THE
      *> DISCRIMINATOR FOR THE CHECKED ARM: the same alignment WRAPPED
      *> is 340282366920938463463374607432 * 10**9 - 2**128 = 231788544,
      *> i.e. +0.231788544, which sits comfortably inside the capacity -
      *> so the pre-fix compiler ran NOT ON SIZE ERROR and overwrote WS
      *> with it. ECST re-runs it under >>TURN EC-SIZE CHECKING ON:
      *> 14.7.5 says the phrase processes the condition and no-phrase
      *> rule 4 names it, so EXCEPTION-STATUS reports EC-SIZE-
      *> TRUNCATION.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB639STORE02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WC    PIC S9(9)V9(9) VALUE 7.
       01 WM    PIC S9(9)V9(9) VALUE 7.
       01 WR    PIC S9(9)V9(9) VALUE 7.
       01 WF    PIC S9(9)V9(9) VALUE 7.
       01 WS    PIC S9(9)V9(9) VALUE 7.
       01 WB    PIC S9(9)V9(9) COMP-5 VALUE 7.
       01 WZ    PIC Z(8)9.9(9) VALUE ZERO.
       01 SHOW  PIC +9(9).9(9).
       01 SHOWB PIC +9(10).9(9).
       PROCEDURE DIVISION.
           COMPUTE WC = 1000000000000000000000000000000.
           MOVE WC TO SHOW.
           DISPLAY "NOPH=" SHOW.
           MOVE 1000000000000000000000000000000 TO WM.
           MOVE WM TO SHOW.
           DISPLAY "MOVE=" SHOW.
           COMPUTE WZ = 1000000000000000000000000000000.
           DISPLAY "EDIT=" WZ.
           COMPUTE WR ROUNDED = 1000000000000000000000000000000.
           MOVE WR TO SHOW.
           DISPLAY "ROUND=" SHOW.
           COMPUTE WB = 1000000000000000000000000000000.
           MOVE WB TO SHOWB.
           DISPLAY "CMP5=" SHOWB.
           COMPUTE WF = 123.456.
           MOVE WF TO SHOW.
           DISPLAY "FIT=" SHOW.
           COMPUTE WS = 340282366920938463463374607432
               ON SIZE ERROR
                   MOVE WS TO SHOW
                   DISPLAY "SIZE=SE " SHOW
               NOT ON SIZE ERROR
                   MOVE WS TO SHOW
                   DISPLAY "SIZE=NOSE " SHOW
           END-COMPUTE.
       >>TURN EC-SIZE CHECKING ON
           COMPUTE WS = 340282366920938463463374607432
               ON SIZE ERROR DISPLAY "ECST=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "ECST=NOSE"
           END-COMPUTE.
       >>TURN EC-SIZE CHECKING OFF
           STOP RUN.
       END PROGRAM PB639STORE02.
      *>--- test
      *> id: pb4092-turn-size-per-name-85
      *> rules: [GR-7.3.25.4-6, GR-14.7.5-3]
      *> portable: unverified
      *>---
      *> PB4092 and PB4093 - the edition boundary of
      *> pb4092_size_checking_is_per_name: COBOL-85 has no compiler
      *> directives and no exception checking, so the >>TURN directive
      *> that enables checking for ONE EC-SIZE name is refused there
      *> (ISO 7.3.25, the TURN directive, is new in COBOL 2002); the
      *> arithmetic itself is COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4092T85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A      PIC 999   VALUE 100.
       01  WS-C      PIC 999   VALUE 7.
       PROCEDURE DIVISION.
       M-1.
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
           COMPUTE WS-C = WS-A * WS-A.
       >>TURN EC-SIZE-OVERFLOW CHECKING OFF
           DISPLAY WS-C.
           STOP RUN.
