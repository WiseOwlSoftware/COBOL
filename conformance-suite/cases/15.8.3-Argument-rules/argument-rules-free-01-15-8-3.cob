*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_acos_argument_domain
*> rules: [AR-15.8.3-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.8.3 AR2 — ACOS argument-1 VALUE domain: the closed interval [-1, +1] is admitted at
      *> BOTH endpoints, and a value outside it sets the EC-ARGUMENT-FUNCTION exception condition.
      *>
      *> THE RULE, --check validated:
      *>   cite.py --check 15.8.3 "The value of argument-1 shall be greater than or equal to"
      *>     -> OK §2023:15.8.3 AR2  "2) The value of argument-1 shall be greater than or equal to -1
      *>        and less than or equal to +1."
      *>   (⚠ NOT r1. §2023:15.8.3 AR1 is "Argument-1 shall be of class numeric" - a different rule,
      *>    already witnessed by negative/pb1-numeric-arg-trig-family. The r1/r2 confusion is live
      *>    in the corpus: 2023/pb13_domain_raise_receiver_shape cites "15.8.3 r1" for THIS value
      *>    rule at its line 17 and "15.84.3 r1" for SQRT's value rule at its line 37, where the
      *>    standard's value rules are §2023:15.8.3 AR2 and §2023:15.84.3 r2.)
      *>
      *> THE CONSEQUENCE, --check validated:
      *>   cite.py --check 15.3 "the EC-ARGUMENT-FUNCTION exception condition is set to exist"
      *>     -> OK §2023:15.3 AR14 (Arguments): "The rules for a function may place constraints on the
      *>        permissible values for arguments ... If the evaluation of an argument results in
      *>        an incorrect value for that argument ... the EC-ARGUMENT-FUNCTION exception
      *>        condition is set to exist."
      *>   cite.py --check 15.3 "the implementor defines the result of the function reference"
      *>     -> OK §2023:15.3 AR14, the same numbered paragraph, closing sentence.
      *>     (cite.py reports the ITEM number, 14) - recorded here rather than the bare clause,
      *>      because an inherited § that names no item is how a wrong number propagates.)
      *>
      *> THE RETURNED VALUES, --check validated:
      *>   cite.py --check 15.8.4 "The returned value is the approximation of the arccosine of
      *>     argument-1 and is greater than or equal to zero and less than or equal to"
      *>     -> OK §2023:15.8.4 RV1 - the codomain is [0, pi].
      *>
      *> ⛔ WHY CHECKING IS TURNED ON, AND WHY NO EXISTING GOLDEN CLOSES THIS ROW. §2023:15.3's closing
      *> sentence makes the RESULT implementor-defined while checking for EC-ARGUMENT-FUNCTION is
      *> not enabled, so with checking OFF this rule has no spec-fixed observable at all -
      *> 2023/pb13_domain_raise_receiver_shape pins the implementor default (0) and the agreement
      *> of the receiver-ful and receiver-less shapes, which is a determination about §2023:15.4, not
      *> this rule. Only with checking ON does the standard fix what must be observed: the
      *> exception condition EXISTS, so the EC-ARGUMENT-FUNCTION declarative runs.
      *>
      *> ⛔ AND WHY THIS FILE CANNOT CARRY EDITION 85. >>TURN and the exception-name declarative are
      *> the 2002+ EC model: below --std 2002 a >>TURN is the hard COBOL0900, so this program is
      *> not compilable at 85 at all. The row spans 85 through 2023 and ACOS is available from 85,
      *> so the arm that IS observable there - r2's admission of the endpoints - is carried by the
      *> companion 85/l1_acos_domain_accept, and r2's REJECT arm has no spec-fixed observable at
      *> COBOL-85 by any test whatever.
      *>
      *> ⛔ BOTH ARMS, AND BOTH ENDPOINTS. A closed-interval rule is falsified from two directions:
      *> by raising on -1 or +1 (over-rejecting legal source, the shape §2023:15.8.4 RV1 then has no
      *> value for) and by staying silent above +1 or below -1. Lines 1-3 are the ACCEPT arm and
      *> 4-7 the REJECT arm. Lines 6-7 sit one unit in the ninth decimal outside each endpoint,
      *> from a runtime data item rather than a literal, so the boundary is measured AT exactly
      *> +/-1 and no constant fold can see the violation.
      *>
      *> The accept arm's values are the mathematical arccosine the rule names, inside §2023:15.8.4
      *> r1's codomain: arccos(+1) = 0, arccos(-1) = pi = 3.14159265358979..., arccos(0) = pi/2 =
      *> 1.57079632679489... §2023:15.4.1 makes a native returned value an implementor-defined
      *> approximation ("When native arithmetic is in effect, the characteristics and
      *> representation of the returned value are defined by the implementor" -- --check OK), so
      *> each is pinned by an inclusive 1E-6 WINDOW - the general_format_intrinsics_batch1
      *> convention - and never by printing this implementation's own digits back at itself.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ACOSDOM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R PIC S9V9(6) VALUE 0.
       01 W-A PIC S9V9(9) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> 1 - the UPPER endpoint, which r2 admits ("less than or equal to +1"). arccos(1) = 0.
           DISPLAY "1-AT-PLUS1".
           COMPUTE W-R = FUNCTION ACOS(1).
           IF W-R >= 0 AND W-R <= 0.000001
               DISPLAY "  V=ZERO"
           ELSE
               DISPLAY "  V=BAD"
           END-IF.
      *> 2 - the LOWER endpoint ("greater than or equal to -1"). arccos(-1) = pi.
           DISPLAY "2-AT-MINUS1".
           COMPUTE W-R = FUNCTION ACOS(-1).
           IF W-R >= 3.141592 AND W-R <= 3.141593
               DISPLAY "  V=PI"
           ELSE
               DISPLAY "  V=BAD"
           END-IF.
      *> 3 - the interior. arccos(0) = pi/2.
           DISPLAY "3-INTERIOR".
           COMPUTE W-R = FUNCTION ACOS(0).
           IF W-R >= 1.570796 AND W-R <= 1.570797
               DISPLAY "  V=HALFPI"
           ELSE
               DISPLAY "  V=BAD"
           END-IF.
      *> 4 - above the upper bound, from a literal.
           DISPLAY "4-ABOVE-PLUS1".
           COMPUTE W-R = FUNCTION ACOS(2).
      *> 5 - below the lower bound, from a literal.
           DISPLAY "5-BELOW-MINUS1".
           COMPUTE W-R = FUNCTION ACOS(-2).
      *> 6 - one unit in the ninth decimal ABOVE +1, from a runtime data item.
           DISPLAY "6-EDGE-ABOVE".
           MOVE 1.000000001 TO W-A.
           COMPUTE W-R = FUNCTION ACOS(W-A).
      *> 7 - the same distance BELOW -1, from a runtime data item.
           DISPLAY "7-EDGE-BELOW".
           MOVE -1.000000001 TO W-A.
           COMPUTE W-R = FUNCTION ACOS(W-A).
           DISPLAY "DONE".
           GOBACK.
END PROGRAM L1ACOSDOM.
*>--- test
*> id: pb952-argument-domain-checking-at-85
*> rules: [AR-15.8.3-2, AR-15.10.3-2]
*> portable: unverified
*>---
      *> ISO 1989:2023 15.3 rule 14's EC-ARGUMENT-FUNCTION is observable only with checking ENABLED ("If the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist and checking for EC-ARGUMENT-FUNCTION is not
      *> enabled, the implementor defines the result"), and >>TURN is the 2002 exception-checking directive, so
      *> below 2002 the bound-adjacent domain witness cannot be written: the directive is the edition gate's
      *> COBOL0900. The positive twin is 2002/pb952_argument_domain_bound_adjacent (kb/Work PB952), which
      *> screens ACOS(1 + 10**-30) - the closest fixed-point argument past +1 - to EC-ARGUMENT-FUNCTION.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB952AT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ABOVE-ONE PIC S9V9(30) VALUE 1.000000000000000000000000000001.
       01 W-R       PIC S9V9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE W-R = FUNCTION ACOS(ABOVE-ONE).
           STOP RUN.
*>--- test
*> id: pb952_argument_domain_bound_adjacent
*> rules: [AR-15.8.3-2, AR-15.10.3-2, AR-15.74.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 15.3 rule 14 - "If the evaluation of an argument results in an incorrect value for
      *> that argument ... the EC-ARGUMENT-FUNCTION exception condition is set to exist" - over the seven
      *> argument-1 VALUE domains the binary64 family's 15.x.3 rules state (kb/Work PB952):
      *>   15.8.3 r2 ACOS / 15.10.3 r2 ASIN  "greater than or equal to -1 and less than or equal to +1"
      *>   15.84.3 r2 SQRT                    "zero or positive"
      *>   15.55.3 r2 LOG / 15.56.3 r2 LOG10  "greater than zero"
      *>   15.9.3 r2 ANNUITY                  "greater than or equal to zero"
      *>   15.74.3 r2 PRESENT-VALUE           "greater than -1"
      *> THE WITNESS IS THE CLOSEST ARGUMENT OUTSIDE EACH BOUND, not a round number: a PIC S9V9(30) item
      *> holds 31 digits (13.18.40.3 SR14's maximum) EXACTLY, so +/-(1 + 10**-30) and -(10**-30) are the
      *> nearest values past +/-1 and 0 any fixed-point argument can take - and every one of them rounds ONTO
      *> the bound in binary64 (1 + 1E-30 is 1.0), which is how the screen used to miss them: ASIN answered
      *> pi/2 and raised nothing. The ACCEPT arm is the bound itself, or the nearest legal value inside it
      *> (PRESENT-VALUE's -0.999...9, which binary64 rounds to the ILLEGAL -1.0 - a screen on the double
      *> raised there). Checking is ON (so 15.3 fixes the observable: the condition EXISTS and the
      *> declarative runs); an accepted value prints its 15.x.4 approximation through a 1E-6 window, never
      *> this implementation's own digits.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB952DOMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ABOVE-ONE   PIC S9V9(30) VALUE  1.000000000000000000000000000001.
       01 BELOW-M1    PIC S9V9(30) VALUE -1.000000000000000000000000000001.
       01 ONE         PIC S9V9(30) VALUE  1.
       01 MINUS-TINY  PIC S9V9(30) VALUE -0.000000000000000000000000000001.
       01 TINY        PIC S9V9(30) VALUE  0.000000000000000000000000000001.
       01 INSIDE-M1   PIC S9V9(30) VALUE -0.999999999999999999999999999999.
       01 AMT         PIC 9(3) VALUE 100.
       01 W-R         PIC S9(3)V9(6) VALUE 0.
       01 W-F         USAGE COMP-2.
       01 PT.
          05 PR       PIC S9V9(30) OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "ACOS-ABOVE-ONE".
           COMPUTE W-R = FUNCTION ACOS(ABOVE-ONE).
           DISPLAY "ACOS-BELOW-MINUS-ONE".
           COMPUTE W-R = FUNCTION ACOS(BELOW-M1).
           DISPLAY "ASIN-ABOVE-ONE".
           COMPUTE W-R = FUNCTION ASIN(ABOVE-ONE).
           DISPLAY "ASIN-BELOW-MINUS-ONE".
           COMPUTE W-R = FUNCTION ASIN(BELOW-M1).
      *>   the bound itself is admitted: arcsin(1) = pi/2 = 1.5707963...
           DISPLAY "ASIN-ONE".
           COMPUTE W-R = FUNCTION ASIN(ONE).
           IF W-R >= 1.570796 AND W-R <= 1.570797
               DISPLAY "  V=HALFPI" ELSE DISPLAY "  V=BAD" END-IF.
           DISPLAY "SQRT-MINUS-TINY".
           COMPUTE W-R = FUNCTION SQRT(MINUS-TINY).
           DISPLAY "LOG-ZERO".
           COMPUTE W-R = FUNCTION LOG(0).
      *>   ln(1E-30) = -30 ln 10 = -69.0775527...; log10(1E-30) = -30.
           DISPLAY "LOG-TINY".
           COMPUTE W-R = FUNCTION LOG(TINY).
           IF W-R >= -69.077553 AND W-R <= -69.077552
               DISPLAY "  V=LN" ELSE DISPLAY "  V=BAD" END-IF.
           DISPLAY "LOG10-MINUS-TINY".
           COMPUTE W-R = FUNCTION LOG10(MINUS-TINY).
           DISPLAY "LOG10-TINY".
           COMPUTE W-R = FUNCTION LOG10(TINY).
           IF W-R >= -30.000001 AND W-R <= -29.999999
               DISPLAY "  V=MINUS30" ELSE DISPLAY "  V=BAD" END-IF.
           DISPLAY "ANNUITY-MINUS-TINY".
           COMPUTE W-R = FUNCTION ANNUITY(MINUS-TINY 3).
           DISPLAY "PRESENT-VALUE-MINUS-ONE".
           COMPUTE W-F = FUNCTION PRESENT-VALUE(-1 AMT).
      *>   the nearest legal rate: no condition (the value is 100 / 1E-30 - kb/Work PB1000 forms the
      *>   discount base 1 + rate on the exact rate; the observable here is the silence).
           DISPLAY "PRESENT-VALUE-INSIDE".
           COMPUTE W-F = FUNCTION PRESENT-VALUE(INSIDE-M1 AMT).
      *>   The same two rates as a table(ALL) lead (kb/Work PB1000): argument-1 is the table's FIRST
      *>   implicit element (15.3 r14), screened on its exact value - the screen used to read the
      *>   enumerated binary64, where INSIDE-M1 is already -1.0, and refused it.
           MOVE -1 TO PR(1).
           MOVE AMT TO PR(2).
           DISPLAY "PRESENT-VALUE-ALL-MINUS-ONE".
           COMPUTE W-F = FUNCTION PRESENT-VALUE(PR(ALL)).
           MOVE INSIDE-M1 TO PR(1).
           DISPLAY "PRESENT-VALUE-ALL-INSIDE".
           COMPUTE W-F = FUNCTION PRESENT-VALUE(PR(ALL)).
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB952DOMAIN.
