*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-formatted-date-format-not-literal
*> rules: [AR-15.39.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.39.3 AR1 — "Argument-1 shall be a national or alphanumeric LITERAL." W-F is a data item, not a
      *> literal. Its CONTENT is a legal basic calendar date format (§2023:15.3.1.2), which §2023:15.39.3 AR2 requires, so
      *> nothing but literal-ness is wrong here and a rejection cannot be attributed to the format-kind screen.
      *> ⚠ THE CONVERSE MUST STAY LEGAL: §2023:8.3.3.6.3 SR1 admits a figurative constant wherever 'literal' appears,
      *> and §2023:13.10 CONSTANT AS names a literal — both are exercised green elsewhere in the corpus, so this file
      *> is the reject side only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NFDTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F PIC X(8) VALUE "YYYYMMDD".
       01 W-S PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-DATE(W-F 143951) TO W-S
           STOP RUN.
       END PROGRAM L1NFDTLIT.
*>--- test
*> id: l1-formatted-date-format-wrong-class
*> rules: [AR-15.39.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.39.3 AR1 — "Argument-1 shall be a national or alphanumeric LITERAL." One sentence, TWO
      *> constraints: a CLASS constraint and a LITERAL-ness constraint. B"1010" satisfies literal-ness
      *> outright, so this file cannot draw the COBOL1517 literal screen; §2023:8.3.3.4.1 puts it in class
      *> BOOLEAN ("Boolean literals are of the class and category boolean"), which is neither "national"
      *> nor "alphanumeric", so the CLASS half is the only thing wrong here.
      *> ⛔ WHY IT IS A SEPARATE FILE. The class screen is PER FUNCTION —
      *> IntrinsicArgumentRules declares ["FORMATTED-DATE"] = Schema("§2023:15.39.3 AR1/r3", ['t','i']) — so
      *> pb124-formatted-alphabetic, which pins the same half for FORMATTED-CURRENT-DATE, is blind to a
      *> change in FORMATTED-DATE's own row (a 't' → 's' there would admit class alphabetic silently), and
      *> l1-formatted-date-format-not-literal reaches only the literal-ness half. pb11-format-wrong-kind is
      *> §2023:15.39.3 AR2's CONTENT screen (COBOL1631), a third question again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NFDTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-DATE(B"1010" 143951) TO W-S
           STOP RUN.
       END PROGRAM L1NFDTCLS.
*>--- test
*> id: pb15_result_type_follows_argument
*> rules: [AR-15.39.3-1, RV-15.39.4-1, AR-15.96.3-3, RV-15.96.4-3, FMT-15.87.2, AR-15.96.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> THE 15.x.1 RESULT-TYPE TABLES: A FUNCTION'S TYPE FOLLOWS ITS ARGUMENTS.
      *>
      *> Twenty 15 functions carry a table in their own .1 clause - "The type of this function depends on the
      *> type of argument-1 as follows" - with an ARGUMENT property on the left and the FUNCTION TYPE on the
      *> right. A national argument-1 makes the function national; an alphanumeric one makes it alphanumeric.
      *>
      *> THIS GOLDEN EXISTS BECAUSE THE CATALOG STORED ONE SCALAR TYPE (fix-queue PB15). Ten of the twenty
      *> were labelled Alphanumeric no matter what they were given. That is a SILENT under-rejection: a
      *> national result labelled alphanumeric walks straight through the 14.9.25.3 Table-16 MOVE guard, so
      *> MOVE FUNCTION TRIM(national-item) TO a PIC X item compiled clean. The four negative fixtures
      *> pb15-*-national-result-to-an pin the rejection; THIS program pins the other half - that the LEGAL
      *> direction still computes the right value, in both the national and the alphanumeric row of the table.
      *>
      *> The two halves matter equally. A "fix" that labelled everything national would pass the negatives and
      *> break every alphanumeric call, which is why each function below is exercised through BOTH rows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB15RT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N1   PIC N(8) VALUE N"ABCDEFGH".
       01 W-N2   PIC N(8) VALUE N"BBBBBBBB".
       01 W-NPAD PIC N(8) VALUE N"  CDE   ".
       01 W-X1   PIC X(8) VALUE "ABCDEFGH".
       01 W-X2   PIC X(8) VALUE "BBBBBBBB".
       01 W-XPAD PIC X(8) VALUE "  CDE   ".
       01 W-NR   PIC N(20).
       01 W-XR   PIC X(20).
       01 W-DATE PIC 9(9) VALUE 100000.
       PROCEDURE DIVISION.
      *> 15.96.1 TRIM - National row and Alphanumeric row of the same table.
           MOVE FUNCTION TRIM(W-NPAD) TO W-NR
           DISPLAY "TRIM-N=[" W-NR "]"
           MOVE FUNCTION TRIM(W-XPAD) TO W-XR
           DISPLAY "TRIM-X=[" W-XR "]"
      *> 15.87.1 SUBSTITUTE - argument-2/argument-3 pairs match argument-1's class (15.87.3).
           MOVE FUNCTION SUBSTITUTE(W-N1 N"A" N"Z") TO W-NR
           DISPLAY "SUBST-N=[" W-NR "]"
           MOVE FUNCTION SUBSTITUTE(W-X1 "A" "Z") TO W-XR
           DISPLAY "SUBST-X=[" W-XR "]"
      *> 15.18.1 CONCAT - 15.18.3 r2 makes the argument list uniform in usage, so argument-1 decides.
           MOVE FUNCTION CONCAT(W-N1 W-N2) TO W-NR
           DISPLAY "CONCAT-N=[" W-NR "]"
           MOVE FUNCTION CONCAT(W-X1 W-X2) TO W-XR
           DISPLAY "CONCAT-X=[" W-XR "]"
      *> 15.39.1 FORMATTED-DATE - argument-1 is the FORMAT literal (15.39.3 r1 admits "a national or
      *> alphanumeric literal"), so the format's type decides the function's - not the integer date it renders.
           MOVE FUNCTION FORMATTED-DATE(N"YYYYMMDD" W-DATE) TO W-NR
           DISPLAY "FMTDATE-N=[" W-NR "]"
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" W-DATE) TO W-XR
           DISPLAY "FMTDATE-X=[" W-XR "]"
      *> 15.97.1 / 15.57.1 / 15.78.1 - the three CA25 already covered; kept so a regression that "fixes" the
      *> new ten by breaking the old three cannot pass.
           MOVE FUNCTION UPPER-CASE(W-N1) TO W-NR
           DISPLAY "UPPER-N=[" W-NR "]"
           MOVE FUNCTION REVERSE(W-X1) TO W-XR
           DISPLAY "REVERSE-X=[" W-XR "]"
      *> 15.59.1 MAX - the six-row uniform-argument table; 15.59.3 r2 requires one class throughout.
           MOVE FUNCTION MAX(W-N1 W-N2) TO W-NR
           DISPLAY "MAX-N=[" W-NR "]"
           MOVE FUNCTION MAX(W-X1 W-X2) TO W-XR
           DISPLAY "MAX-X=[" W-XR "]"
           GOBACK.
END PROGRAM PB15RT.
*>--- test
*> id: pb11-format-wrong-kind
*> rules: [AR-15.39.3-2]
*> portable: unverified
*>---
      *> ISO 15.39.3 r2 - "The content of argument-1 shall be a date format." "hhmmss" is a legal TIME format
      *> (15.3.3.1) and therefore not a date format, so FORMATTED-DATE shall reject it. Before the recognizer
      *> it was accepted and the function returned "000000" - a fabricated value, not an error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB11NEGKIND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(30).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-DATE("hhmmss" 100000) TO T
           STOP RUN.
*>--- test
*> id: l1_formatted_date_integer_date_form
*> rules: [AR-15.39.3-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.39.3 AR3 — "Argument-2 shall be a value in integer date form": the FULL interval, both ends and
      *> both directions of the violation, for FORMATTED-DATE.
      *>
      *> §2023:15.5.2 is what "integer date form" MEANS, and it states an interval, not a ceiling: "A value in integer
      *> date form is a positive integer that represents a number of days succeeding December 31, 1600, in the
      *> Gregorian calendar. It shall be greater than zero and shall be less than or equal to the value of
      *> FUNCTION INTEGER-OF-DATE (99991231), which is 3,067,671." The same clause fixes the epoch — "a starting
      *> date of Monday, January 1, 1601 … integer date 1 was a Monday" — so integer date 1 IS 1601-01-01 and
      *> 3,067,671 IS 9999-12-31, which §2023:15.3.1.2's basic calendar date format renders as 16010101 and 99991231
      *> (§2023:15.39.4 RV1: "a representation of the date contained in argument-2 according to the format in
      *> argument-1").
      *>
      *> Outside that interval the argument is an incorrect value for the argument, so ISO §2023:15.3 applies: "If the
      *> evaluation of an argument results in an incorrect value for that argument … the EC-ARGUMENT-FUNCTION
      *> exception condition is set to exist." With checking enabled the declarative fires and RESUME AT NEXT
      *> STATEMENT leaves the receiver untouched, so CAUGHT is the assertion and step 7 proves the receiver was
      *> never written by any of the four raising calls. §2023:15.3's OTHER arm — "if … checking … is not enabled, the
      *> implementor defines the result of the function reference" — is why the exception, and not a default
      *> value, is what this file asserts: a default result is implementor-defined and cannot be derived here.
      *>
      *> THE IN-RANGE ENDPOINTS ARE NOT DECORATION. A guard that raised on everything would satisfy steps 3-6 and
      *> be wrong; steps 1 and 2 are what make the interval an interval.
      *>
      *> STEP 6 IS THE NARROWING ARM, and it is the site this inventory row names (IntrinsicRenderer#AsInt):
      *> 184,467,440,737,096,955 × 100 + 67 = 18,446,744,073,709,695,567 = 2^64 + 143,951. A cast that wrapped
      *> modulo 2^64 would hand the function 143,951 — a perfectly plausible integer date (1995-02-15) — and print
      *> 19950215 from an argument nineteen orders of magnitude away, with the §2023:15.5.2 guard never reached. A value
      *> the receiving body cannot represent is an incorrect argument under §2023:15.3, so it raises there instead.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDIDF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R   PIC X(8) VALUE SPACES.
       01 P18   PIC 9(18) VALUE 184467440737096955.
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
      *> §2023:15.5.2's lower endpoint: "greater than zero", and integer date 1 is the epoch itself.
           DISPLAY "1-LOW-ENDPOINT-1".
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 1) TO W-R.
           DISPLAY "  " W-R.
      *> §2023:15.5.2's upper endpoint: INTEGER-OF-DATE(99991231) = 3,067,671.
           DISPLAY "2-HIGH-ENDPOINT-3067671".
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 3067671) TO W-R.
           DISPLAY "  " W-R.
      *> Zero is not "greater than zero".
           DISPLAY "3-ZERO-NOT-IN-INTEGER-DATE-FORM".
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 0) TO W-R.
      *> One past the stated ceiling.
           DISPLAY "4-PAST-CEILING-3067672".
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 3067672) TO W-R.
      *> Negative: "a positive integer" excludes it, and the low end is a bound, not a sign test.
           DISPLAY "5-NEGATIVE".
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" -5) TO W-R.
      *> 2^64 + 143,951 — the narrowing arm; a wrapping cast would print 19950215 at step 7.
           DISPLAY "6-BEYOND-THE-CARRIER".
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" P18 * 100 + 67)
               TO W-R.
      *> The receiver still holds step 2's value: no raising call stored anything.
           DISPLAY "7-RECEIVER-UNTOUCHED".
           DISPLAY "  " W-R.
           STOP RUN.
       END PROGRAM L1FDIDF1.
