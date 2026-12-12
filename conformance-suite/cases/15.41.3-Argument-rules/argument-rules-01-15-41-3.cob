      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1-formatted-time-format-boolean-literal
      *> rules: [AR-15.41.3-1]
      *> portable: unverified
      *>---
      *> ISO 15.41.3 1): argument-1 shall be a national or
      *> ALPHANUMERIC literal. 8.3.3.4.1: "Boolean literals are of the
      *> class and category boolean." A boolean literal IS a literal,
      *> and it is neither national nor alphanumeric, so it is the one
      *> shape the rule's CLASS half has to turn away on its own - the
      *> literal-ness half cannot see it. That is why this fixture
      *> exists alongside the non-literal one: the two halves of a
      *> single sentence cover disjoint shapes, and deleting either
      *> would leave legal-looking source silently accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1FTBOOLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-TIME(B"0101" 45296) TO R.
           STOP RUN.
      *>--- test
      *> id: l1-formatted-time-format-not-literal
      *> rules: [AR-15.41.3-1]
      *> portable: unverified
      *>---
      *> ISO 15.41.3 1): "Argument-1 shall be a national or
      *> alphanumeric literal." A DATA ITEM is not a literal, so a
      *> program that names one there is not conforming and shall be
      *> diagnosed. This is the LITERAL half of the rule, and nothing
      *> under this function's name exercised it: the only
      *> spec-derived witness of the shared literal-ness arm in the
      *> tree drives it under FORMATTED-DATE's 15.39.3 r1 row, a
      *> different rule on a different function.
      *> The format's CONTENT is a perfectly good time format
      *> (15.3.3.1, extended common time), so the rejection can only
      *> come from the literal-ness screen and never from the
      *> 15.41.3 2) content screen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1FTNONLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FMT PIC X(8) VALUE "hh:mm:ss".
       01 R   PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-TIME(FMT 45296) TO R.
           STOP RUN.
      *>--- test
      *> id: l1_formatted_time_national_format
      *> rules: [AR-15.41.3-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:15.41.3 AR1 — FORMATTED-TIME argument-1, national literal
      *> "Argument-1 shall be a national or alphanumeric literal": the
      *> NATIONAL half, which no golden in the corpus exercised, and
      *> the alphanumeric half beside it as the control.
      *> 8.3.3.5.1 - "National literals are of
      *> the class and category national" - makes N"hh:mm:ss" exactly
      *> the literal the rule's first word admits, and 15.41.1's type
      *> table makes the FUNCTION type follow argument-1's type
      *> (Alphanumeric -> Alphanumeric, National -> National). A
      *> national format literal therefore returns a NATIONAL value,
      *> received in PIC N and rendered through 15.26 DISPLAY-OF.
      *>
      *> THE VALUES, DERIVED FROM THE RULE TEXT.
      *> 15.5.5 - "A value in standard numeric time form is a numeric
      *> value representing seconds past midnight", so 45296 is
      *> 12*3600 + 34*60 + 56 = 12:34:56.
      *> 15.3.3.1 - the EXTENDED common time format with integer
      *> seconds is hh : mm : ss and "the two colon characters appear
      *> in the data", so "hh:mm:ss" renders 12:34:56 in eight
      *> characters; the BASIC form "contains six characters" with no
      *> separators, so "hhmmss" renders 123456.
      *> 15.3.3.5 - a UTC format is a common time format "followed by
      *> a single uppercase 'Z' character"; 15.41.4 2) makes the time
      *> portion reflect "the adjustment of the value in argument-2 by
      *> the offset in argument-3", and 15.3.3.6.1 1) fixes the
      *> direction: a plus sign means the common time portion "is
      *> adjusted downward by the offset values to represent UTC".
      *> 12:34:56 - 02:00 = 10:34:56, so "10:34:56Z", nine characters.
      *>
      *> THE ALPHANUMERIC CONTROL PRINTS THE SAME CHARACTERS. 15.41.4
      *> 1) makes the returned value "a representation of the standard
      *> numeric time contained in argument-2 according to the format
      *> in argument-1" - the two admitted argument types differ in
      *> the returned TYPE (15.41.1) and never in the representation,
      *> so a divergence between the NAT- and ANU- pairs below is a
      *> defect in one of the two channels, not a property of either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NA6 PIC N(6).
       01 NA8 PIC N(8).
       01 NA9 PIC N(9).
       01 AL6 PIC X(6).
       01 AL8 PIC X(8).
       01 AL9 PIC X(9).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME(N"hh:mm:ss" 45296) TO NA8
           DISPLAY "NAT-EXT=[" FUNCTION DISPLAY-OF(NA8) "]"
           MOVE FUNCTION FORMATTED-TIME(N"hhmmss" 45296) TO NA6
           DISPLAY "NAT-BAS=[" FUNCTION DISPLAY-OF(NA6) "]"
           MOVE FUNCTION FORMATTED-TIME(N"hh:mm:ssZ" 45296 120) TO NA9
           DISPLAY "NAT-UTC=[" FUNCTION DISPLAY-OF(NA9) "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss" 45296) TO AL8
           DISPLAY "ANU-EXT=[" AL8 "]"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 45296) TO AL6
           DISPLAY "ANU-BAS=[" AL6 "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 45296 120) TO AL9
           DISPLAY "ANU-UTC=[" AL9 "]"
           GOBACK.
       END PROGRAM L1FT01.
      *>--- test
      *> id: l1_formatted_time_seconds_range_ec
      *> rules: [AR-15.41.3-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:15.41.3 AR3 — argument-2 outside standard numeric time form
      *> RAISES EC-ARGUMENT-FUNCTION, at BOTH ends of the interval.
      *>
      *> "Argument-2 shall be a value in standard numeric time form."
      *> 15.5.5 defines that form as "a numeric value representing
      *> seconds past midnight", and 7.3.17.4 5) fixes its range:
      *> "When OFF is specified or implied, a standard numeric time
      *> form value shall be greater than or equal to zero and less
      *> than 86,400." No LEAP-SECOND directive is written here, so
      *> 7.3.17.4 1) implies the OFF phrase and that is the range in
      *> force.
      *>
      *> WHAT THE STANDARD ITSELF REQUIRES IS THE EXCEPTION, NOT A
      *> VALUE. 15.3 14): "If the evaluation of an argument results in
      *> an incorrect value for that argument ... according to the
      *> rules specified in the function definition and no exception
      *> condition was raised during item identification or expression
      *> evaluation, the EC-ARGUMENT-FUNCTION exception condition is
      *> set to exist"; the same rule leaves the RESULT to the
      *> implementor, and only "if ... checking for EC-ARGUMENT-
      *> FUNCTION is not enabled". Every existing witness of this rule
      *> (pb11_datetime_format_grammar's SEC-OVER,
      *> pb65_leap_second_off's T5) runs with checking OFF and so pins
      *> that implementor-defined result, never the exception the
      *> standard mandates. This one turns checking ON and asserts the
      *> exception - and the LOW end of the interval had no witness of
      *> any kind.
      *>
      *>   1  0 is the lowest legal value: 00:00:00, so "000000"
      *>      under the 15.3.3.1 basic six-character format. No EC.
      *>   2  86399 is the highest: 23*3600 + 59*60 + 59, so
      *>      "235959". No EC.
      *>   3  -1 is not "greater than or equal to zero", so it is not
      *>      a value in standard numeric time form and 15.3 14)
      *>      applies.
      *>   4  86400 is not "less than 86,400", likewise.
      *>   5  RESUME AT NEXT STATEMENT abandons the failed MOVE, so
      *>      the receiver still holds probe 2's value - the returned
      *>      value never reached it. CAUGHT is the assertion; the
      *>      receiver is the corroboration that nothing was stored.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FT03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P6 PIC X(6) VALUE SPACES.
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
           DISPLAY "1-LOW-BOUND-LEGAL".
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 0) TO P6.
           DISPLAY "  [" P6 "]".
           DISPLAY "2-HIGH-BOUND-LEGAL".
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86399) TO P6.
           DISPLAY "  [" P6 "]".
           DISPLAY "3-BELOW-ZERO".
           MOVE FUNCTION FORMATTED-TIME("hhmmss" -1) TO P6.
           DISPLAY "4-AT-86400".
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86400) TO P6.
           DISPLAY "5-RECEIVER-UNTOUCHED".
           DISPLAY "  [" P6 "]".
           GOBACK.
       END PROGRAM L1FT03.
      *>--- test
      *> id: l1_formatted_time_offset_normalization
      *> rules: [AR-15.41.3-6, RV-15.41.4-2, RV-15.41.4-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:15.41.4 2)/3) — the UTC adjustment across MIDNIGHT
      *> in both directions, and the DIRECT reflection at both ends of
      *> standard numeric time form.
      *>
      *> THE SIGN CONVENTION IS THE STANDARD'S, NOT AN ASSUMPTION.
      *> 15.3.3.6.1 1) - a plus sign means the common time portion of
      *> the data "is adjusted downward by the offset values to
      *> represent UTC"; 2) - a minus sign means it "is adjusted
      *> upward". 15.41.3 4) makes argument-3 "an integer
      *> representation of offset from UTC expressed in minutes", so a
      *> positive argument-3 subtracts and a negative one adds.
      *>
      *> WHY A CROSSING MUST NORMALIZE. 15.3.3.3 confines the hours
      *> subfield of the data to "a value from 00 to 23 inclusive" and
      *> the minutes subfield to 00..59, so the only representation of
      *> an adjustment that leaves the day which the format can hold
      *> at all is the congruent time of day.
      *>   R1  3600 = 01:00:00 with +120: 01:00:00 - 02:00 is one hour
      *>       before midnight, i.e. 23:00:00        -> "23:00:00Z"
      *>   R2  82800 = 23:00:00 with -120: 23:00:00 + 02:00 is one
      *>       hour after midnight, i.e. 01:00:00    -> "01:00:00Z"
      *>   R3  45296 = 12:34:56 with +120            -> "10:34:56Z"
      *>       the mid-range control: the adjustment applies and stays
      *>       inside the day, so R1/R2 cannot be read as a lost offset
      *>
      *> 15.41.4 3) - with an OFFSET format "the value in argument-2
      *> is reflected directly in the time portion of the returned
      *> value, and the offset in argument-3 is reflected directly in
      *> the offset portion". No adjustment at all. The two ENDS of
      *> the interval are where a leaked UTC adjustment would have to
      *> wrap and so become unmistakable. 15.3.3.6.1 gives the offset
      *> subformat of a basic offset time format as "five characters:
      *> a plus sign; two lowercase 'h' characters ... and two
      *> lowercase 'm' characters", so 300 minutes renders +0500 and
      *> -300 renders -0500.
      *>   R4  86399 = 23:59:59 with -300  -> "235959-0500"
      *>   R5  0     = 00:00:00 with +300  -> "000000+0500"
      *>   R6  18867.812479168304 s with +300. 18867 = 05:14:27 by
      *>       15.5.5, and 15.3.3.2 says the decimal separator "does
      *>       not appear in the data associated with a basic common
      *>       time format with fractional seconds representation", so
      *>       the two fraction digits (.8124... -> 81) abut the
      *>       seconds: "05142781+0500". That is also the answer Annex
      *>       D.31.5.6 states for these exact three arguments; the
      *>       annex is INFORMATIVE, so the expectation is derived
      *>       from the normative rules and D.31.5.6 is corroboration
      *>       - but it is the one datetime worked example of the
      *>       standard's own that nothing ran FORWARD (pb23 runs
      *>       D.31.5.8 and D.31.5.9, both of them inverses).
      *>       WARNING: D.31.5.6 also asserts that for a UTC or offset
      *>       format "the third parameter is required (although it
      *>       may be zero)". That contradicts the NORMATIVE 15.41.3
      *>       6), which says an omitted argument-3 "shall be
      *>       evaluated as though 0 were specified". The normative
      *>       rule governs, and R7/R8 pin it.
      *>
      *> 15.41.3 6) - "If argument-3 is omitted and the time portion
      *> of the format in argument-1 is a UTC format or an offset
      *> format, the function shall be evaluated as though 0 were
      *> specified", so R7 and R8 shall be character-identical; a
      *> guard present on only one of the two paths separates them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WSEC PIC 9(5)V9(12) VALUE 18867.812479168304.
       01 P9   PIC X(9).
       01 P11  PIC X(11).
       01 P13  PIC X(13).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 3600 120) TO P9
           DISPLAY "R1-UTC-UNDER=[" P9 "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 82800 -120) TO P9
           DISPLAY "R2-UTC-OVER=[" P9 "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 45296 120) TO P9
           DISPLAY "R3-UTC-MID=[" P9 "]"
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 86399 -300)
               TO P11
           DISPLAY "R4-OFF-TOP=[" P11 "]"
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 0 300)
               TO P11
           DISPLAY "R5-OFF-BOT=[" P11 "]"
           MOVE FUNCTION FORMATTED-TIME("hhmmss.ss+hhmm" WSEC 300)
               TO P13
           DISPLAY "R6-D31-5-6=[" P13 "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 45296) TO P9
           DISPLAY "R7-OMIT=[" P9 "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ" 45296 0) TO P9
           DISPLAY "R8-ZERO=[" P9 "]"
           GOBACK.
       END PROGRAM L1FT02.
