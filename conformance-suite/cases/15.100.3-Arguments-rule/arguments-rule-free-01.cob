*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb248_year_to_yyyy_arg1_domain
*> rules: [AR-15.100.3-1]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO 15.100.3 r1 - YEAR-TO-YYYY argument-1's VALUE domain, both arms. The row AR-15.100.3-1 was held
      *> at PARTIAL by two things: the integer-ness half (kb/Work PB248 - a floating-point argument-1 passed
      *> the 15.3 type-6 screen and was truncated) and the absence of any fixture pinning r1's REJECT edge.
      *> PB248 closed the first; this closes the second, so the row's evidence is complete on both halves.
      *>
      *> THE RULE, --check validated:
      *>   cite.py --check 15.100.3 "Argument-1 shall be a nonnegative integer that is less than 100"
      *>     -> OK 15.100.3 1). The domain is the closed interval [0, 99]: 0 is admitted ("nonnegative"),
      *>     99 is admitted ("less than 100"), 100 and every negative value are not.
      *>   cite.py --check 15.3 "the EC-ARGUMENT-FUNCTION exception condition is set to exist"
      *>     -> OK 15.3 14). Checking is TURNED ON because 15.3's closing sentence makes the RESULT
      *>     implementor-defined while checking is off - with it off this rule has no spec-fixed
      *>     observable at all, and a green test would prove nothing.
      *>
      *> THE ACCEPTED VALUES, DERIVED FROM 15.100.4 (not observed). With argument-2 = 50 and argument-3 =
      *> 2000, maximum-year = argument-2 + argument-3 = 2050 (r1), and FUNCTION MOD(2050, 100) = 50.
      *>   argument-1 = 0  : 50 >= 0  is TRUE  -> r2a: 0  + 100 * INTEGER(2050/100) = 0  + 100*20 = 2000
      *>   argument-1 = 99 : 50 >= 99 is FALSE -> r2b: 99 + 100 * (INTEGER(2050/100) - 1) = 99 + 1900 = 1999
      *>   argument-1 = 50 : 50 >= 50 is TRUE  -> r2a: 50 + 100*20 = 2050
      *> argument-3 is written explicitly so the window is FIXED and the expected values do not depend on
      *> the year at the time of execution (15.100.3 r5 / NOTE 2 - an omitted argument-3 slides).
      *>
      *> BOTH ARMS, AND BOTH ENDPOINTS. A closed-interval rule is falsified from two directions: by raising
      *> on 0 or 99 (over-rejecting legal source) and by staying silent at 100 or below zero. Lines 1-3 are
      *> the ACCEPT arm and 4-5 the REJECT arm; line 5 comes from a runtime data item so no constant fold
      *> can see the violation.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB248Y2YDOMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> W-R is UNSIGNED so the accepted values display as plain digits; every value r2a/r2b can
      *> produce here is a positive four-digit year. W-A is signed - it carries the negative REJECT probe.
       01 W-R PIC 9(4) VALUE 0.
       01 W-A PIC S9(4) VALUE 0.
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
      *> 1 - the LOWER endpoint, which r1 admits ("nonnegative").
           DISPLAY "1-AT-ZERO".
           COMPUTE W-R = FUNCTION YEAR-TO-YYYY(0, 50, 2000).
           DISPLAY "  V=" W-R.
      *> 2 - the UPPER endpoint, which r1 admits ("less than 100").
           DISPLAY "2-AT-99".
           COMPUTE W-R = FUNCTION YEAR-TO-YYYY(99, 50, 2000).
           DISPLAY "  V=" W-R.
      *> 3 - the interior, on r2a's side of the MOD comparison.
           DISPLAY "3-INTERIOR".
           COMPUTE W-R = FUNCTION YEAR-TO-YYYY(50, 50, 2000).
           DISPLAY "  V=" W-R.
      *> 4 - one above the upper bound, from a literal.
           DISPLAY "4-AT-100".
           COMPUTE W-R = FUNCTION YEAR-TO-YYYY(100, 50, 2000).
      *> 5 - below zero, from a runtime data item.
           DISPLAY "5-NEGATIVE".
           MOVE -1 TO W-A.
           COMPUTE W-R = FUNCTION YEAR-TO-YYYY(W-A, 50, 2000).
           DISPLAY "DONE".
           STOP RUN.
*>--- test
*> id: pb58-yeartoyyyy-frac
*> rules: [AR-15.100.3-2]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.100.3 r2: "Argument-2 shall be an integer" - a scaled item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGYEARTOYYYYFRAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION YEAR-TO-YYYY(N9 N9V).
           STOP RUN.
*>--- test
*> id: l1-year-to-yyyy-float-item
*> rules: [AR-15.100.3-3, AR-15.100.3-6, RV-15.100.4-1]
*> portable: unverified
*>---
      *> ISO §2023:15.100.3 AR1 read through §2023:15.3's argument TYPES — YEAR-TO-YYYY's argument-1 on a FLOATING-POINT
      *> carrier, which is where three of this function's inventory rows recorded their residue.
      *> "Argument-1 shall be a nonnegative integer that is less than 100."
      *> (cite.py --check 15.100.3 "Argument-1 shall be a nonnegative integer that is less than 100" -> OK,
      *> §2023:15.100.3 rule 1.)
      *>
      *> §2023:15.3's type 6 (Integer) admits exactly two things — "an arithmetic expression that will ALWAYS
      *> result in an integer value" or "an integer data item". A floating-point item is neither: §2023:14.6.8.3
      *> sets its content to "the algebraic value of the sending operand", so its DECLARED value set
      *> contains non-integers and no reference to it is provably integral, whatever this run happens to
      *> store. It is a TYPE test, not a value test — the same argument the scale arm has applied to a
      *> PIC 9V9 since kb/Work PB40, extended to the float flag by PB248.
      *>
      *> ⛔ WHY THIS FIXTURE IS WRITTEN ON YEAR-TO-YYYY SPECIFICALLY. The rows AR-15.100.3-3, AR-15.100.3-6
      *> and RV-15.100.4-1 each recorded their open half as "the float carrier": FUNCTION YEAR-TO-YYYY(F)
      *> over a COMP-2 F, whose Real-lane body once defaulted the omitted argument-3 to a literal 0 and so
      *> answered the §2023:15.3 default 0 on source r3 requires to window against the execution year. That
      *> body's overload split is fixed (kb/Work PB119), and this fixture pins the OTHER half of the
      *> disposition: for CONFORMING source the lane is not reachable at all, because the argument is
      *> refused at bind. Both halves matter — a compiler that stopped rejecting here would silently reopen
      *> the lane, and nothing else in the corpus would notice.
      *>
      *> ⚠ IT IS A CONFORMANCE REJECTION, NOT A CAPABILITY GAP: --permissive accepts the same reference as a
      *> documented coercion extension and the Real-lane body then answers correctly. The rules' own
      *> windowing content is measured on the lane conforming source DOES reach, by
      *> conformance:cases/15.100.3-Arguments-rule/l1_year_to_yyyy_defaults_and_sum_window.
      *> Expected: COBOL1627, the intrinsic-argument-class diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1Y2YF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WF USAGE COMP-2.
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 76 TO WF.
           COMPUTE R = FUNCTION YEAR-TO-YYYY(WF).
           DISPLAY R.
           STOP RUN.
       END PROGRAM NEGL1Y2YF.
*>--- test
*> id: l1_year_to_yyyy_defaults_and_sum_window
*> rules: [AR-15.100.3-3, AR-15.100.3-6, RV-15.100.4-1]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.100.3 AR3, §2023:15.100.3 AR6 and §2023:15.100.4 RV1 — YEAR-TO-YYYY's omitted-argument-2 default, the
      *> window its two arguments' SUM has to fall in, and the maximum-year that sum IS.
      *>   r3  "If argument-2 is omitted, the function shall be evaluated as though 50 were specified for
      *>       argument-2."
      *>   r6  "The sum of the values of argument-2 and argument-3 shall be less than 10000 and greater
      *>       than 1699."
      *>   §2023:15.100.4 RV1  "Maximum-year is calculated as follows: (argument-2 + argument-3)"
      *> (cite.py --check 15.100.3 on r3 and r6, and --check 15.100.4 "Maximum-year is calculated as
      *> follows" -> OK at rules 3, 6 and 1.)
      *>
      *> ⛔ r3 GOVERNS EXACTLY ONE REFERENCE SHAPE. The §2023:15.100.2 general format is
      *> FUNCTION YEAR-TO-YYYY ( argument-1 [ argument-2 [ argument-3 ] ] ) with argument-3 NESTED inside
      *> argument-2's brackets, so an omitted argument-2 implies an omitted argument-3 and the only
      *> reference r3 governs is the ONE-ARGUMENT one. Before this fixture the only witness for r3 called
      *> the C# runtime API directly (CobolDateWindowingTests) — it never compiled a one-argument COBOL
      *> reference, so it could not see the renderer's lane dispatch at all.
      *>
      *> THE SLIDING PROBES EVALUATE THE STANDARD'S OWN EXPRESSIONS AND COMPARE. r5 defines the omitted
      *> argument-3 as FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4)) — written out below, so the expected
      *> value is derived at run time from the rules rather than pinned to a calendar year that would flip
      *> this golden every January. maximum-year is r1's (argument-2 + argument-3) with r3's 50, and the
      *> returned value is §2023:15.100.4 RV2's two-armed equivalent arithmetic expression, transcribed verbatim:
      *>       r2a  argument-1 + 100 * (FUNCTION INTEGER (maximum-year / 100))     when MOD >= argument-1
      *>       r2b  argument-1 + 100 * (FUNCTION INTEGER (maximum-year / 100) - 1) otherwise
      *> Four argument-1 values — 0, 30, 76, 99 — straddle the r2a/r2b split whatever MOD(maximum-year, 100)
      *> is in the year of the run, so no single wrong default reproduces all four answers. Each probe also
      *> asserts the one-argument form against the TWO-argument form with 50 WRITTEN, which is r3 itself:
      *> that equality fails for every default other than 50, and the derived-expression check is what stops
      *> the pair from agreeing because both are wrong.
      *>
      *> THE r6 PROBES ARE MATCHED PAIRS ONE YEAR APART ON EACH BOUND, ON YEAR-TO-YYYY ITSELF. No fixture
      *> pinned either boundary on any function before this: pb65_date_windowing writes
      *> DAY-TO-YYYYDDD(85365, 9000, 1995), whose sum of 10995 is far outside the window and so cannot tell
      *> a bound at 10000 from one at 20000. Argument-3 is 1650 or 9999 in every probe — both satisfy r4
      *> ("an integer greater than 1600 and less than 10000"), so a raised exception here is attributable to
      *> r6 and to nothing else.
      *>   SUM1700   (30 50 1650): maximum-year 1700, MOD 0 < 30 -> r2b -> 30 + 100*(17-1) = 1630. LEGAL:
      *>             1700 is "greater than 1699".
      *>   SUM1699   (30 49 1650): maximum-year 1699 is NOT greater than 1699 -> EC-ARGUMENT-FUNCTION.
      *>   SUM9999   (30 0 9999): maximum-year 9999, MOD 99 >= 30 -> r2a -> 30 + 100*99 = 9930. LEGAL:
      *>             9999 is "less than 10000".
      *>   SUM10000  (30 1 9999): maximum-year 10000 is NOT less than 10000 -> EC-ARGUMENT-FUNCTION.
      *>   Checking is ON, so §2023:15.3 AR14's exception is the observable rather than its implementor-
      *>   defined result; RESUME AT NEXT STATEMENT abandons the failed COMPUTE, and the receiver still
      *>   holding the previous probe's value corroborates that nothing was stored.
      *>   NOTE1     (98 -15 2008) is §2023:15.100.4 NOTE 1's own second example: maximum-year 1993 — which only
      *>             comes out if r1's sum is SIGNED, with no abs and no clamp — MOD 93 < 98 -> r2b -> 1898.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1Y2YWIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EY   PIC 9(4).
       01 MX   PIC 9(4).
       01 A1   PIC 9(2).
       01 EXPV PIC S9(9).
       01 R    PIC S9(9).
       01 R2   PIC S9(9).
       01 TAG  PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE EY = FUNCTION NUMVAL(FUNCTION CURRENT-DATE(1:4))
           COMPUTE MX = 50 + EY
           MOVE "S00" TO TAG
           MOVE 0 TO A1
           PERFORM SLIDE-P
           MOVE "S30" TO TAG
           MOVE 30 TO A1
           PERFORM SLIDE-P
           MOVE "S76" TO TAG
           MOVE 76 TO A1
           PERFORM SLIDE-P
           MOVE "S99" TO TAG
           MOVE 99 TO A1
           PERFORM SLIDE-P
           COMPUTE R = FUNCTION YEAR-TO-YYYY(30 50 1650)
           IF R = 1630
               DISPLAY "SUM1700 OK" ELSE DISPLAY "SUM1700 BAD " R END-IF
           DISPLAY "SUM1699-LOW"
           COMPUTE R = FUNCTION YEAR-TO-YYYY(30 49 1650)
           IF R = 1630
               DISPLAY "  UNTOUCHED" ELSE DISPLAY "  STORED " R END-IF
           COMPUTE R = FUNCTION YEAR-TO-YYYY(30 0 9999)
           IF R = 9930
               DISPLAY "SUM9999 OK" ELSE DISPLAY "SUM9999 BAD " R END-IF
           DISPLAY "SUM10000-HIGH"
           COMPUTE R = FUNCTION YEAR-TO-YYYY(30 1 9999)
           IF R = 9930
               DISPLAY "  UNTOUCHED" ELSE DISPLAY "  STORED " R END-IF
           COMPUTE R = FUNCTION YEAR-TO-YYYY(98 -15 2008)
           IF R = 1898
               DISPLAY "NOTE1 OK" ELSE DISPLAY "NOTE1 BAD " R END-IF
           STOP RUN.
       SLIDE-P.
           IF FUNCTION MOD(MX 100) >= A1
               COMPUTE EXPV = A1 + 100 * FUNCTION INTEGER(MX / 100)
           ELSE
               COMPUTE EXPV = A1 + 100 * (FUNCTION INTEGER(MX / 100) - 1)
           END-IF
           COMPUTE R = FUNCTION YEAR-TO-YYYY(A1)
           COMPUTE R2 = FUNCTION YEAR-TO-YYYY(A1 50)
           IF R = EXPV AND R2 = EXPV
               DISPLAY TAG " OK"
           ELSE
               DISPLAY TAG " BAD " R " " R2 " " EXPV
           END-IF.
       END PROGRAM L1Y2YWIN.
*>--- test
*> id: pb119_windowing_float_args
*> rules: [AR-15.100.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB119 — the date-windowing functions' FLOAT lane with argument-3 OMITTED (ISO 15.100.3 r3: "If
      *> argument-2 is omitted, the function shall be evaluated as though 50 were specified" and the omitted
      *> argument-3 defaults to NUMVAL(CURRENT-DATE(1:4)) per r5 — the EXECUTION year). The defect passed the
      *> omitted argument-3 to the core as an explicit 0, which the r4 "greater than 1600" screen rejected: the
      *> 15.3 default 0 came back (or the run aborted under checking) on conforming source. The exact lane was
      *> correct — the two-arm dispatch shape (#6); the sweep fixed all three windowing twins.
      *> The float ARGUMENTS force the Real lane. Deterministic checks: the WRITTEN-argument-3 forms are
      *> clock-free and hand-derived per 15.100.4 r1 (maximum-year = arg2 + arg3 - 1; returned = arg1 + 100 *
      *> int((maximum-year - arg1) / 100)): YEAR-TO-YYYY(50.0 60 3000): max 3059, (3059-50)/100 -> 30 ->
      *> 50 + 3000 = 3050. The OMITTED form windows on the execution year: any run of this suite is past 2020,
      *> so YEAR-TO-YYYY(99.0) lies in (1900, 2200) — pre-fix it was 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB119WF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION YEAR-TO-YYYY(50.0 60 3000)
           IF R = 3050 DISPLAY "WRIT OK" ELSE DISPLAY "WRIT BAD " R END-IF
           COMPUTE R = FUNCTION YEAR-TO-YYYY(99.0)
           IF R > 1900 AND R < 2200
               DISPLAY "OMIT OK" ELSE DISPLAY "OMIT BAD " R END-IF
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(590401.0 20 1985)
           IF R = 19590401 DISPLAY "DATE OK" ELSE DISPLAY "DATE BAD " R END-IF
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(59100.0 20 1985)
           IF R = 1959100 DISPLAY "DAY OK" ELSE DISPLAY "DAY BAD " R END-IF
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(590401.0)
           IF R > 19000000 AND R < 22000000
               DISPLAY "DOMIT OK" ELSE DISPLAY "DOMIT BAD " R END-IF
           GOBACK.
END PROGRAM PB119WF.
