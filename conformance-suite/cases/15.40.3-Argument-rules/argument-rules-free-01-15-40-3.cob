*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-fdt-argument1-boolean-literal
*> rules: [AR-15.40.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.40.3 AR1 - "Argument-1 shall be a NATIONAL or ALPHANUMERIC
      *> literal." A boolean literal is a literal, and §2023:8.3.3.4.1 puts it
      *> outside both listed categories - "Boolean literals are of the class
      *> and category boolean". §2023:15.40.1's type
      *> table has exactly two rows, Alphanumeric and National, and gives the
      *> function no type at all for any other argument-1 category - which
      *> is why this is a rejection rather than a defaulted result.
      *> The accept side, both listed categories, is the positive golden
      *> 2023/l1_fdt_argument1_literal_kinds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDTNEG5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME(B"0101" 143951 45296) TO R
           STOP RUN.
*>--- test
*> id: l1-fdt-argument1-not-a-literal
*> rules: [AR-15.40.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.40.3 AR1 - "Argument-1 shall be a national or alphanumeric
      *> LITERAL." A PIC X(15) data item holding the very same characters is
      *> of the right CATEGORY and still is not a literal, which is the half
      *> of r1 a class screen cannot see. It matters because §2023:15.40.3 AR2's
      *> combined-format screen and §2023:15.40.3 AR6's zone screen are both
      *> decided at BIND time from the literal's content - a data item defers
      *> both to run time, where §2023:15.40.2's own format offers no place to
      *> report them.
      *> The accept side of r1, both admitted literal categories, is the
      *> positive golden 2023/l1_fdt_argument1_literal_kinds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDTNEG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC X(15) VALUE "YYYYMMDDThhmmss".
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME(F 143951 45296) TO R
           STOP RUN.
*>--- test
*> id: l1-fdt-national-result-to-alphanumeric
*> rules: [AR-15.40.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.40.3 AR1 admits "a national or alphanumeric literal" for
      *> argument-1, and §2023:15.40.1's type table makes the FUNCTION's type
      *> follow it: "National | National". So a NATIONAL format literal makes
      *> FORMATTED-DATETIME a national function, and §2023:14.9.25.3 SR10's
      *> Table 16 gives the National sending row a "No" under an
      *> alphanumeric receiver.
      *>
      *> THIS IS THE LINE THAT MAKES r1's NATIONAL LEG OBSERVABLE. Table 16's
      *> Alphanumeric sending row gives National "Yes", so the positive
      *> golden's `MOVE ... (N"...") TO a PIC N item` would compile even if
      *> the result were mis-typed alphanumeric - the accept side cannot tell
      *> the two apart, and only this rejection can. Its FORMATTED-DATE twin
      *> is pb15-formatted-date-national-result-to-an; §2023:15.40.1 is a separate
      *> table from §2023:15.39.1 and had no witness of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDTNEG6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME(N"YYYYMMDDThhmmss"
               143951 45296) TO R
           STOP RUN.
*>--- test
*> id: l1_fdt_argument1_literal_kinds
*> rules: [AR-15.40.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.40.3 AR1 - "Argument-1 shall be a national or alphanumeric
      *> literal." BOTH admitted spellings, and the OBSERVABLE that tells
      *> them apart: §2023:15.40.1's type table makes the FUNCTION's type follow
      *> argument-1's ("Alphanumeric | Alphanumeric", "National | National"),
      *> so an alphanumeric format literal yields a result a PIC X item may
      *> receive and a national one yields a national result.
      *>
      *> ⚠ ONLY ONE OF THE TWO MOVES BELOW DISCRIMINATES, and §2023:14.9.25.3
      *> rule 10's Table 16 says which. Its Alphanumeric row gives National
      *> "Yes", so the NAT- lines would compile even if the result were
      *> mis-typed alphanumeric; its National row gives Alphanumeric "No", so
      *> the AN- lines are the ones a mis-typing breaks. The missing half -
      *> that the NATIONAL literal really does make the function national -
      *> is the negative l1-fdt-national-result-to-alphanumeric, which is
      *> what makes r1's national leg OBSERVABLE rather than merely
      *> accepted. This file's own job is the accept side of both spellings:
      *> both are admitted and both compute the same value.
      *>
      *> The other half of r1 - LITERAL-ness - is the negative corpus:
      *> l1-fdt-argument1-not-a-literal (COBOL1517, a PIC X data item) and
      *> l1-fdt-argument1-boolean-literal (COBOL1627, a literal that is
      *> neither national nor alphanumeric).
      *>
      *> Derivation of the values (§2023:15.5.2 integer date 1 = 1601-01-01, so
      *> 143951 = 1995-02-15; §2023:15.5.5 45296 seconds past midnight = 12:34:56;
      *> §2023:15.3.3.7 combined = date, T, time, basic with basic and extended
      *> with extended; §2023:15.3.3.1 an extended common time format carries its
      *> two colons in the data, §2023:15.3.1.2 an extended calendar date its two
      *> hyphens).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(40).
       01 NR PIC N(40).
       01 D  PIC 9(7) VALUE 143951.
       01 S  PIC 9(5) VALUE 45296.
       PROCEDURE DIVISION.
       MAIN.
      *> The ALPHANUMERIC-literal row of §2023:15.40.1's table.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D S) TO R
           DISPLAY "AN-BASIC=" R
      *> The NATIONAL-literal row of the same table.
           MOVE FUNCTION FORMATTED-DATETIME(N"YYYYMMDDThhmmss" D S)
               TO NR
           DISPLAY "NAT-BASIC=" NR
      *> Both rows again over an EXTENDED combined format, so the spelling of
      *> the literal cannot be confused with the shape of the format.
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss" D S)
               TO R
           DISPLAY "AN-EXT=" R
           MOVE FUNCTION FORMATTED-DATETIME(N"YYYY-MM-DDThh:mm:ss" D S)
               TO NR
           DISPLAY "NAT-EXT=" NR
           GOBACK.
END PROGRAM L1FDT02.
*>--- test
*> id: l1_fdt_argument2_integer_date_form
*> rules: [AR-15.40.3-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.40.3 AR3 - "Argument-2 shall be a value in integer date
      *> form." §2023:15.5.2 IS that form: "A value in integer date form is a
      *> positive integer that represents a number of days succeeding
      *> December 31, 1600, in the Gregorian calendar. It shall be greater
      *> than zero and shall be less than or equal to the value of FUNCTION
      *> INTEGER-OF-DATE (99991231), which is 3,067,671."
      *>
      *> So the admissible interval is [1, 3067671] and BOTH ends are legal
      *> values, not merely non-errors. Outside it §2023:15.3 AR14 applies -
      *> "If the evaluation of an argument results in an incorrect value for
      *> that argument ... the EC-ARGUMENT-FUNCTION exception condition is
      *> set to exist" - which is what the declarative below observes. The
      *> RESULT on a violating leg is NOT asserted: rule 14's last sentence
      *> makes it implementor-defined when checking is not enabled, so only
      *> the exception is a spec-derived expectation.
      *>
      *> A LOCAL combined format is used throughout so that r3's own screen
      *> is what is measured: the §2023:15.40.4 RV2 UTC roll can also carry a date
      *> out of the form, and that interaction is r25_utc_roll_date_range's.
      *>
      *> Derivation of the two legal values (§2023:15.5.2's epoch, integer date
      *> 1 = 1601-01-01): 1 renders 16010101 and 3067671 renders 99991231,
      *> which is the clause's own stated maximum. §2023:15.5.5: 45296 seconds
      *> past midnight is 12:34:56.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(40).
       01 S PIC 9(5) VALUE 45296.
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
      *> The FLOOR is a legal value, not a boundary to avoid.
           DISPLAY "1-FLOOR-ONE"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" 1 S) TO R
           DISPLAY "  " R
      *> The CEILING §2023:15.5.2 names in words.
           DISPLAY "2-CEILING-3067671"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" 3067671 S)
               TO R
           DISPLAY "  " R
      *> "shall be GREATER THAN zero" - zero itself is not.
           DISPLAY "3-ZERO-IS-NOT-GREATER-THAN-ZERO"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" 0 S) TO R
      *> ...and neither is a negative value; the rule has a FLOOR as well as
      *> a ceiling, and a guard written only at the top would pass line 5.
           DISPLAY "4-NEGATIVE-IS-BELOW-THE-FLOOR"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" -1 S) TO R
      *> The first value past the ceiling - 9999-12-31 is the last date with
      *> an integer date form, so 3067672 denotes no date at all.
           DISPLAY "5-ONE-PAST-THE-CEILING"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" 3067672 S)
               TO R
           STOP RUN.
*>--- test
*> id: l1_formatted_datetime_offset_magnitude
*> rules: [AR-15.40.3-5, AR-15.40.3-6]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.40.3 AR5 — FORMATTED-DATETIME's argument-4 MAGNITUDE bound, both arms.
      *> "Argument-4 is an integer specifying the offset from UTC expressed in minutes. If argument-4 is
      *> specified, the magnitude of the value shall be less than or equal to 1439."
      *> (cite.py --check 15.40.3 "the magnitude of the value shall be less than or equal to 1439" -> OK,
      *> §2023:15.40.3 rule 5.) The clause's own NOTE explains the number: "The offset value 1439 represents
      *> 23 hours 59 minutes, which is one minute less than a day."
      *>
      *> ⛔ THE RULE'S OBLIGATION IS THE EXCEPTION, NOT A VALUE. §2023:15.3 AR14: an argument that "results in
      *> an incorrect value for that argument ... according to the rules specified in the function
      *> definition" sets EC-ARGUMENT-FUNCTION; the RESULT is implementor-defined and only when checking is
      *> not enabled. So this program turns checking ON and asserts the exception. Enforced NOWHERE before
      *> kb/Work PB11 landed CobolDate.OffsetOutOfRange: 2000 minutes rendered offset-hours 33 and 9999
      *> rendered 166, both violating §2023:15.3.3.6.2 ("The offset-hours subfield ... shall contain a value from
      *> 00 to 23 inclusive") and the second one overflowing the width the format describes — a fabricated
      *> value with no exception condition, never mere over-acceptance.
      *>
      *> THE FORMAT IS AN OFFSET FORMAT, which is what §2023:15.40.3 AR6 requires before argument-4 may be written
      *> at all (its violation is conformance:cases/15.40.3-Argument-rules/l1-formatted-datetime-offset-local-format). §2023:15.40.4
      *> r3 then fixes the expectation without any arithmetic: "the value in argument-3 is reflected DIRECTLY
      *> in the time portion of the returned value, and the offset in argument-4 is reflected DIRECTLY in the
      *> offset portion" — so the time never moves and only the offset field changes across the five probes.
      *>
      *> Hand-derived values. Integer date 153569 is 2021-06-16 (§2023:15.5.2 epoch 1601-01-01 = 1, as
      *> 2014/formatted_datetime pins); 45296 seconds is 12:34:56 (§2023:15.5.5). §2023:15.3.3.6.1 gives the EXTENDED
      *> offset subformat as "six characters: a plus sign; two lowercase 'h' characters representing the
      *> offset-hours subfield; a colon character; and two lowercase 'm' characters representing the
      *> offset-minutes subfield", and its later paragraph fixes probe 3's sign: "If the values contained in
      *> offset-hours and offset-minutes subfields of data in a receiving field associated with an offset
      *> subformat are both zero, the position corresponding to the plus sign in the format shall contain a
      *> plus sign" — so a zero offset renders "+00:00", not "-00:00" and not "000:00":
      *>   1  +1439 = 23 h 59 m at the bound        -> "2021-06-16T12:34:56+23:59"   (legal, no EC)
      *>   2  -1439 the negative bound              -> "2021-06-16T12:34:56-23:59"   (legal, no EC)
      *>   3  0, the r7 identity's written form     -> "2021-06-16T12:34:56+00:00"   (legal, no EC)
      *>   4  +1440 is one minute past the bound  -> EC-ARGUMENT-FUNCTION
      *>   5  -1440 the negative side of it       -> EC-ARGUMENT-FUNCTION
      *>   6  RESUME AT NEXT STATEMENT abandons the failed MOVE, so the receiver still holds probe 3's value.
      *>      CAUGHT is the assertion; the untouched receiver corroborates that no returned value reached it.
      *> The bound is measured by a MATCHED PAIR one minute apart on each side: a guard at any other number
      *> would move exactly one of the four lines.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDTOFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ID  PIC 9(7) VALUE 153569.
       01 WS-SEC PIC 9(5) VALUE 45296.
       01 P25    PIC X(25) VALUE SPACES.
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
           DISPLAY "1-PLUS-BOUND".
           MOVE FUNCTION FORMATTED-DATETIME(
               "YYYY-MM-DDThh:mm:ss+hh:mm", WS-ID, WS-SEC, 1439) TO P25.
           DISPLAY "  [" P25 "]".
           DISPLAY "2-MINUS-BOUND".
           MOVE FUNCTION FORMATTED-DATETIME(
               "YYYY-MM-DDThh:mm:ss+hh:mm", WS-ID, WS-SEC, -1439) TO P25.
           DISPLAY "  [" P25 "]".
           DISPLAY "3-ZERO".
           MOVE FUNCTION FORMATTED-DATETIME(
               "YYYY-MM-DDThh:mm:ss+hh:mm", WS-ID, WS-SEC, 0) TO P25.
           DISPLAY "  [" P25 "]".
           DISPLAY "4-PLUS-OVER".
           MOVE FUNCTION FORMATTED-DATETIME(
               "YYYY-MM-DDThh:mm:ss+hh:mm", WS-ID, WS-SEC, 1440) TO P25.
           DISPLAY "5-MINUS-OVER".
           MOVE FUNCTION FORMATTED-DATETIME(
               "YYYY-MM-DDThh:mm:ss+hh:mm", WS-ID, WS-SEC, -1440) TO P25.
           DISPLAY "6-RECEIVER-UNTOUCHED".
           DISPLAY "  [" P25 "]".
           STOP RUN.
       END PROGRAM L1FDTOFF.
*>--- test
*> id: l1-formatted-datetime-offset-local-format
*> rules: [AR-15.40.3-6]
*> portable: unverified
*>---
      *> ISO §2023:15.40.3 AR6 — "Argument-4 shall not be specified if the time portion of the format in
      *> argument-1 is neither a UTC format nor an offset format."
      *> (cite.py --check 15.40.3 "Argument-4 shall not be specified if the time portion of the format in
      *> argument-1 is neither a UTC format nor an offset format" -> OK, §2023:15.40.3 rule 6.)
      *>
      *> THE RULE IS FULLY COMPILE-TIME DECIDABLE and therefore a DIAGNOSTIC, not a run-time check: r1
      *> already makes argument-1 a literal, so the binder holds the format string and the argument COUNT at
      *> the same point. "YYYYMMDDThhmmss" is a combined date and time format whose time portion is a
      *> COMMON time format — §2023:15.3.3.5 makes a UTC format "a common time format followed by 'Z'", and
      *> §2023:15.3.3.6 makes an offset format one carrying an explicit '+hhmm' / '+hh:mm' subformat — so this
      *> format's time portion is LOCAL and is neither. The fourth argument is therefore barred.
      *>
      *> ⛔ THE PREDICATE IS THE §2023:15.3.1/§2023:15.3.2 FORMAT RECOGNISER, NOT AN 'is there a Z anywhere' PROXY:
      *> the zone comes from DateTimeFormatGrammar.Describe's classifier, which is why a trailing 'Z' on a
      *> DATE portion cannot be mistaken for a UTC time portion.
      *>
      *> MEASURED BEFORE kb/Work PB11: this exact reference compiled with zero diagnostics, printed
      *> 20210616T123456 and SILENTLY DISCARDED argument-4 — the value the program wrote had no effect and
      *> no report, which is the fabricated-agreement failure mode, not over-acceptance.
      *>
      *> ⚠ THE CONVERSE IS LEGAL AND MUST STAY LEGAL: omitting argument-4 for a UTC or offset format "shall
      *> be evaluated as though 0 were specified" (§2023:15.40.3 AR7), so the screen is deliberately one-sided.
      *> The legal side of THIS rule — argument-4 written against an OFFSET format — is
      *> conformance:cases/15.40.3-Argument-rules/l1_formatted_datetime_offset_magnitude, which would go red if the screen widened.
      *> Expected: COBOL1633, the datetime-offset-argument-not-permitted diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1FDTLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P20 PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss", 153569,
               45296, 120) TO P20.
           DISPLAY P20.
           STOP RUN.
       END PROGRAM NEGL1FDTLOC.
*>--- test
*> id: l1_fdt_offset_omitted_is_zero
*> rules: [AR-15.40.3-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.40.3 AR7 - "If argument-4 is omitted and the time portion of
      *> the format in argument-1 is a UTC format or an offset format, the
      *> function shall be evaluated as though 0 were specified for
      *> argument-4."
      *>
      *> THE RULE IS AN EQUIVALENCE AND HAS TWO PREMISES, so it is measured
      *> as an equivalence over both: for each of the four format shapes the
      *> premise admits - basic UTC, extended UTC, basic offset, extended
      *> offset (§2023:15.3.3.5, §2023:15.3.3.6) - the omitted form and the explicit
      *> zero form are computed into two separate items and COMPARED. A
      *> DIFFER on any line is the failure, and printing both values keeps a
      *> pair that agreed by both being blank from reading as a pass.
      *>
      *> This is the CONVERSE of §2023:15.40.3 AR6, whose rejection is pinned by
      *> negative/pb11-offset-arg-local-format-datetime (COBOL1633): an
      *> offset argument is barred only for a LOCAL time portion, and
      *> omitting it for a UTC or offset portion is expressly legal.
      *>
      *> Derivations. §2023:15.5.2: 143951 = 1995-02-15. §2023:15.5.5: 45296 seconds
      *> past midnight = 12:34:56. §2023:15.40.4 RV2: a UTC format shows
      *> argument-3 adjusted by argument-4, and an adjustment by zero is the
      *> value itself, so the time portion stays 12:34:56 and §2023:15.3.3.5
      *> appends the Z. §2023:15.40.4 RV3: an offset format shows argument-4
      *> directly in the offset portion, and §2023:15.3.3.6.1 requires that when
      *> the offset-hours and offset-minutes subfields are both zero "the
      *> position corresponding to the plus sign in the format shall contain
      *> a plus sign" - its NOTE 3 spells the two renderings out, +0000 for
      *> the basic subformat and +00:00 for the extended one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(40).
       01 B PIC X(40).
       01 D PIC 9(7) VALUE 143951.
       01 S PIC 9(5) VALUE 45296.
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:15.3.3.5 - a BASIC UTC time portion.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" D S) TO A
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" D S 0)
               TO B
           DISPLAY "UTC-B-OMIT=" A
           DISPLAY "UTC-B-ZERO=" B
           IF A = B DISPLAY "UTC-B=SAME" ELSE DISPLAY "UTC-B=DIFFER"
           END-IF
      *> §2023:15.3.3.5 - an EXTENDED UTC time portion.
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ssZ" D S)
               TO A
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ssZ"
               D S 0) TO B
           DISPLAY "UTC-E-OMIT=" A
           DISPLAY "UTC-E-ZERO=" B
           IF A = B DISPLAY "UTC-E=SAME" ELSE DISPLAY "UTC-E=DIFFER"
           END-IF
      *> §2023:15.3.3.6 - a BASIC offset time portion.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm" D S)
               TO A
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S 0) TO B
           DISPLAY "OFF-B-OMIT=" A
           DISPLAY "OFF-B-ZERO=" B
           IF A = B DISPLAY "OFF-B=SAME" ELSE DISPLAY "OFF-B=DIFFER"
           END-IF
      *> §2023:15.3.3.6 - an EXTENDED offset time portion.
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss+hh:mm"
               D S) TO A
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss+hh:mm"
               D S 0) TO B
           DISPLAY "OFF-E-OMIT=" A
           DISPLAY "OFF-E-ZERO=" B
           IF A = B DISPLAY "OFF-E=SAME" ELSE DISPLAY "OFF-E=DIFFER"
           END-IF
           GOBACK.
END PROGRAM L1FDT05.
