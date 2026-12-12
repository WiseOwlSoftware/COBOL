*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb65_date_windowing
*> rules: [AR-15.23.3-4, AR-15.23.3-6, AR-15.25.3-4, AR-15.25.3-6, RV-15.25.4-1, AR-15.100.3-4, AR-15.100.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.100.3 / §2023:15.23 / §2023:15.25 — omitted-ness is the ARITY, never a value (fix-queue PB65).
      *> An EXPLICIT argument-3 of 0 violates r4 ("greater than 1600") and takes the EC-ARGUMENT-
      *> FUNCTION path with the documented default 0 — the old in-band sentinel silently windowed it
      *> against the execution year. And an errored delegation returns the default WHOLE: the
      *> DAY-TO-YYYYDDD wrapper no longer manufactures nnn on top of an errored YEAR-TO-YYYY (r6:
      *> 9000+1995 = 10995 is out of window). Derivations: DATE-TO-YYYYMMDD(851003, 10, 1900) —
      *> max = 1910, 10 < 85 ⇒ r2b: 85+100×(19−1) = 1885 ⇒ 18851003; YEAR-TO-YYYY(50, 10, 1900) —
      *> 10 < 50 ⇒ 1850; the two error shapes ⇒ 0, whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65DATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D8 PIC 9(8).
       01 D7 PIC 9(7).
       01 Y4 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE D8 = FUNCTION DATE-TO-YYYYMMDD(851003, 10, 1900)
           DISPLAY "OK-A3=" D8
           COMPUTE Y4 = FUNCTION YEAR-TO-YYYY(50, 10, 1900)
           DISPLAY "YY-A3=" Y4
           COMPUTE D8 = FUNCTION DATE-TO-YYYYMMDD(851003, 10, 0)
           DISPLAY "ZERO-A3=" D8
           COMPUTE D7 = FUNCTION DAY-TO-YYYYDDD(85365, 9000, 1995)
           DISPLAY "R6VIOL=" D7
           GOBACK.
END PROGRAM PB65DATE.
*>--- test
*> id: l1_windowing_omitted_arg3
*> rules: [AR-15.23.3-5, AR-15.25.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:15.23.3 AR5 / §2023:15.25.3 AR5 — an OMITTED argument-3 evaluates as though
      *> "(FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4)))" had been written there.
      *>
      *> BOTH RULES ARE THE SAME SENTENCE, verbatim, one for DATE-TO-YYYYMMDD and
      *> one for DAY-TO-YYYYDDD: "If argument-3 is omitted, the function shall be
      *> evaluated as though the following were specified for argument-3:
      *> (FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4)))". A rule that states an
      *> EQUIVALENCE is tested by writing the construct BOTH ways and asserting the
      *> results are identical — clock-INDEPENDENT, because both spellings read the
      *> same clock in the same run, where any literal expectation for the omitted
      *> form would drift every January 1.
      *>
      *> ⛔ r5's EXPRESSION CANNOT BE WRITTEN IN THE ARGUMENT-3 SLOT, and an earlier
      *> draft of this file wrote it there. §2023:8.4.3.2.3 SR11: "A numeric function
      *> shall not be specified where an integer operand is required, even though a
      *> particular reference of the numeric function might yield an integer value."
      *> §2023:15.67.1 makes NUMVAL a NUMERIC function ("The type of this function is
      *> numeric"); §2023:15.23.3 AR4 and §2023:15.25.3 AR4 make argument-3 "an integer greater
      *> than 1600 and less than 10000", which §2023:15.3 type 6 admits only as "an
      *> arithmetic expression that will always result in an integer value or an
      *> integer data item". r5 says the omitted form is EVALUATED AS THOUGH that
      *> expression were specified — an evaluation equivalence, not a licence to
      *> write it. (The rejection is already pinned, for the general shape, by
      *> negative/pb40-numeric-function-in-integer-position.) So r5's value is
      *> STAGED through an integer item by a COMPUTE, whose receiver is not an
      *> integer operand position — the only conforming spelling of the substituted
      *> value, and therefore the only one a POSITIVE golden may carry.
      *>
      *> ⛔ AND AN EQUALITY MUST BE ABLE TO FAIL. YEAR-TO-YYYY's answer is a step
      *> function of the execution year with 100-YEAR PLATEAUS, so a fixed
      *> argument-1 of 851003 with argument-2 = 10 returns 19851003 in EVERY year
      *> from about 1990 to about 2085: an implementation that hard-coded a year, or
      *> read a second clock skewed by less than that, would pass an identity built
      *> on it. That is not hypothetical here — this row was once OVERTURNED because
      *> YearToYyyy defaulted through the run unit's clock while CurrentDate read a
      *> different one (kb/Work R21, "one run unit, one clock").
      *> The probes therefore put the WINDOW BOUNDARY ON THE EXECUTION YEAR itself.
      *> With YY = MOD(CY,100) and argument-1 = YY*10000 + 1003, §2023:15.100.4 gives:
      *>   argument-2 = 0  -> maximum-year = CY, MOD(CY,100) = YY, and YY >= YY is
      *>     TRUE, so r2a returns YY + 100*INTEGER(CY/100) = CY. A year one LOW
      *>     makes MOD = YY-1 < YY, takes r2b, and drops a century.
      *>   argument-2 = -1 -> maximum-year = CY-1, which takes r2b. A year one HIGH
      *>     makes maximum-year = CY, takes r2a, and gains a century.
      *> The two together break on a ONE-YEAR skew in either direction. Both stay
      *> legal: §2023:15.23.3 AR6 / §2023:15.25.3 AR6 need CY and CY-1 inside 1699..10000, and
      *> §2023:15.23.3 AR1 / §2023:15.25.3 AR1 cap argument-1 at 991003 < 1000000 and
      *> 99365 < 100000 (both positive, since 1003 and 365 survive YY = 0).
      *>
      *> TWO CLOCK-FREE WITNESSES stand beside the equality so it cannot pass on
      *> pairs of equal zeros:
      *>  · THE VALUE IS REAL. §2023:15.23.4 RV1 makes the result
      *>    "(FUNCTION YEAR-TO-YYYY (YY, argument-2, argument-3) * 10000 + mmdd)"
      *>    with "mmdd = FUNCTION MOD (argument-1, 10000)", so the low four digits
      *>    are 1003 whatever the year is; §2023:15.25.4 RV1's "nnn = FUNCTION MOD
      *>    (argument-1, 1000)" gives 365 the same way.
      *>  · ARGUMENT-3 IS LOAD-BEARING. Two EXPLICIT argument-3 values must give
      *>    DIFFERENT answers, or the equality would also hold for a compiler that
      *>    ignored argument-3 entirely. Hand-derived from §2023:15.100.4 (r1
      *>    maximum-year = argument-2 + argument-3):
      *>      (851003, 10, 1900): YY = 85, max = 1910, MOD(1910,100) = 10, and
      *>      10 >= 85 is FALSE, so r2b -> 85 + 100 * (INTEGER(1910/100) - 1)
      *>      = 85 + 1800 = 1885, giving 18851003.
      *>      (851003, 10, 2000): max = 2010, MOD = 10 < 85, r2b -> 85 + 1900
      *>      = 1985, giving 19851003.
      *>      (85365, 10, 1900) -> 1885 * 1000 + 365 = 1885365; (…, 2000) -> 1985365.
      *>
      *> THE COMMA SEPARATORS ON THE PROBE LINES ARE LOAD-BEARING TOO. §2023:8.3.5 SR2
      *> makes them legal anywhere a space separator is ("the COBOL characters comma
      *> and semicolon, immediately followed by a space, are separators that may be
      *> used anywhere the separator space is used") — and here they are REQUIRED:
      *> written space-separated, "A1 -1" reads as the arithmetic expression A1 - 1,
      *> one argument, not two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1WIN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CY      PIC 9(4).
       01 YY      PIC 9(2).
       01 A1      PIC 9(6).
       01 B1      PIC 9(5).
       01 A-OM-0  PIC 9(8).
       01 A-EX-0  PIC 9(8).
       01 A-OM-M1 PIC 9(8).
       01 A-EX-M1 PIC 9(8).
       01 J-OM-0  PIC 9(7).
       01 J-EX-0  PIC 9(7).
       01 J-OM-M1 PIC 9(7).
       01 J-EX-M1 PIC 9(7).
       01 MMDD    PIC 9(4).
       01 NNN     PIC 9(3).
       01 CTL8    PIC 9(8).
       01 CTL7    PIC 9(7).
       PROCEDURE DIVISION.
       MAIN.
      *> r5's own expression, staged once into an integer item. A COMPUTE receiver
      *> is not an integer operand position, so §2023:8.4.3.2.3 SR11 does not reach it.
           COMPUTE CY = FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4))
           COMPUTE YY = FUNCTION MOD(CY, 100)
           COMPUTE A1 = YY * 10000 + 1003
           COMPUTE B1 = YY * 1000 + 365
      *> ── §2023:15.23.3 AR5, DATE-TO-YYYYMMDD ──────────────────────────────────────
      *> argument-2 = 0 puts the window's last year AT the execution year, so an
      *> argument-3 one year LOW changes the answer by a century.
           COMPUTE A-OM-0 = FUNCTION DATE-TO-YYYYMMDD(A1, 0)
           COMPUTE A-EX-0 = FUNCTION DATE-TO-YYYYMMDD(A1, 0, CY)
      *> argument-2 = -1 puts it one year BELOW, so an argument-3 one year HIGH
      *> changes the answer by a century the other way.
           COMPUTE A-OM-M1 = FUNCTION DATE-TO-YYYYMMDD(A1, -1)
           COMPUTE A-EX-M1 = FUNCTION DATE-TO-YYYYMMDD(A1, -1, CY)
           IF A-OM-0 = A-EX-0 AND A-OM-M1 = A-EX-M1
               DISPLAY "DATE-R5=OK"
           ELSE
               DISPLAY "DATE-R5=BAD " A-OM-0 " " A-EX-0 " "
                   A-OM-M1 " " A-EX-M1
           END-IF
           COMPUTE MMDD = FUNCTION MOD(A-OM-0, 10000)
           DISPLAY "DATE-MMDD=" MMDD
           IF A-OM-0 > 16000000
               DISPLAY "DATE-YEAR-IN-WINDOW=OK"
           ELSE
               DISPLAY "DATE-YEAR-IN-WINDOW=BAD " A-OM-0
           END-IF
           COMPUTE CTL8 = FUNCTION DATE-TO-YYYYMMDD(851003 10 1900)
           DISPLAY "DATE-A3-1900=" CTL8
           COMPUTE CTL8 = FUNCTION DATE-TO-YYYYMMDD(851003 10 2000)
           DISPLAY "DATE-A3-2000=" CTL8
      *> ── §2023:15.25.3 AR5, DAY-TO-YYYYDDD ────────────────────────────────────────
           COMPUTE J-OM-0 = FUNCTION DAY-TO-YYYYDDD(B1, 0)
           COMPUTE J-EX-0 = FUNCTION DAY-TO-YYYYDDD(B1, 0, CY)
           COMPUTE J-OM-M1 = FUNCTION DAY-TO-YYYYDDD(B1, -1)
           COMPUTE J-EX-M1 = FUNCTION DAY-TO-YYYYDDD(B1, -1, CY)
           IF J-OM-0 = J-EX-0 AND J-OM-M1 = J-EX-M1
               DISPLAY "DAY-R5=OK"
           ELSE
               DISPLAY "DAY-R5=BAD " J-OM-0 " " J-EX-0 " "
                   J-OM-M1 " " J-EX-M1
           END-IF
           COMPUTE NNN = FUNCTION MOD(J-OM-0, 1000)
           DISPLAY "DAY-NNN=" NNN
           IF J-OM-0 > 1600000
               DISPLAY "DAY-YEAR-IN-WINDOW=OK"
           ELSE
               DISPLAY "DAY-YEAR-IN-WINDOW=BAD " J-OM-0
           END-IF
           COMPUTE CTL7 = FUNCTION DAY-TO-YYYYDDD(85365 10 1900)
           DISPLAY "DAY-A3-1900=" CTL7
           COMPUTE CTL7 = FUNCTION DAY-TO-YYYYDDD(85365 10 2000)
           DISPLAY "DAY-A3-2000=" CTL7
           GOBACK.
       END PROGRAM L1WIN01.
*>--- test
*> id: pb311_date_day_windowing_r6_bounds
*> rules: [AR-15.23.3-6, AR-15.25.3-6]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.23.3 AR6 / §2023:15.25.3 AR6 — the SUM WINDOW of the two composite windowing functions, with an
      *> EXPLICIT argument-3 chosen FAR FROM THE EXECUTION YEAR on both bounds (kb/Work PB311).
      *>   §2023:15.23.3 AR6  "The sum of the year at the time of execution and the value of argument-2 shall be
      *>                 less than 10000 and greater than 1699."
      *>   §2023:15.25.3 AR6  "The sum of the values of argument-2 and argument-3 shall be less than 10000 and
      *>                 greater than 1699."
      *>   §2023:15.23.1     "Argument-3 specifies the year at the time of execution."
      *> (cite.py --check on each -> OK; the DATE sentence at rule 6 of 15.23.3, the DAY one at rule 6 of
      *> 15.25.3, the General sentence at 15.23.1.)
      *>
      *> THE TWO WORDINGS ARE ONE RULE. §2023:15.23.3 AR6 is worded on "the year at the time of execution", but the
      *> same function's §2023:15.23.1 DEFINES that year as argument-3 (when argument-3 is omitted r5 supplies the
      *> real execution year, so the two coincide). So the DATE sum is argument-2 + argument-3, exactly
      *> §2023:15.25.3 AR6's, and §2023:15.23.4 RV1 delegates the arithmetic to FUNCTION YEAR-TO-YYYY (YY, argument-2,
      *> argument-3), whose own §2023:15.100.3 AR6 is the same sum. A reading that keyed the DATE window on the
      *> machine clock instead would make an explicit argument-3 irrelevant to r6 while §2023:15.23.4 RV1 still
      *> hands it to the core; the probes below separate the two readings by writing argument-3 where the
      *> clock year cannot reach: the legal highs use argument-3 = 1700 with argument-2 near 8300 (clock
      *> year + argument-2 would be > 10000), the legal lows use argument-3 = 2100 with argument-2 = -400
      *> (clock year - 400 would be < 1700 until the year 2100), and one violation has a clock-legal
      *> argument-2 against an out-of-window argument-3 sum.
      *> Before this fixture the only r6-shaped line in the corpus was pb65_date_windowing's
      *> DAY-TO-YYYYDDD(85365, 9000, 1995), whose sum of 10995 is far outside the window; it cannot tell a
      *> bound at 10000 from one at 20000, and DATE-TO-YYYYMMDD had no r6 witness at all.
      *>
      *> Derivations (§2023:15.100.4: maximum-year = argument-2 + argument-3; r2a when MOD(max, 100) >= YY,
      *> YY + 100 * INTEGER(max / 100); r2b otherwise, YY + 100 * (INTEGER(max / 100) - 1)); YY = 85, so
      *> mmdd = 1003 and nnn = 365 (§2023:15.23.4 RV1 / §2023:15.25.4 RV1):
      *>   LOW1700   (-400, 2100) max 1700 > 1699 LEGAL; MOD 0 < 85 -> r2b -> 85 + 100*16 = 1685
      *>             -> 1685*10000 + 1003 = 16851003; DAY 1685*1000 + 365 = 1685365.
      *>   LOW1699   (-401, 2100) max 1699 is NOT greater than 1699 -> EC-ARGUMENT-FUNCTION.
      *>   HIGH9999  (8299, 1700) max 9999 < 10000 LEGAL; MOD 99 >= 85 -> r2a -> 85 + 100*99 = 9985
      *>             -> 99851003; DAY 9985365.
      *>   HIGH10000 (8300, 1700) max 10000 is NOT less than 10000 -> EC-ARGUMENT-FUNCTION.
      *>   A3SUM     (7000, 3000) max 10000 -> EC-ARGUMENT-FUNCTION even though a clock-year-keyed sum
      *>             (about 2026 + 7000 = 9026) would be legal.
      *> Argument-3 is 1700, 2100 or 3000 in every probe, inside r4's "greater than 1600 and less than 10000",
      *> so a raised exception is attributable to r6 alone. Checking is ON, so §2023:15.3 AR14's exception is the
      *> observable rather than its implementor-defined result; RESUME AT NEXT STATEMENT abandons the failed
      *> COMPUTE and the receiver still holding the previous probe's value shows nothing was stored.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB311R6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC S9(9).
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
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(851003 -400 2100)
           IF R = 16851003
               DISPLAY "DATE-LOW1700 OK"
           ELSE
               DISPLAY "DATE-LOW1700 BAD " R
           END-IF
           DISPLAY "DATE-LOW1699"
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(851003 -401 2100)
           IF R = 16851003
               DISPLAY "  UNTOUCHED" ELSE DISPLAY "  STORED " R END-IF
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(851003 8299 1700)
           IF R = 99851003
               DISPLAY "DATE-HIGH9999 OK"
           ELSE
               DISPLAY "DATE-HIGH9999 BAD " R
           END-IF
           DISPLAY "DATE-HIGH10000"
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(851003 8300 1700)
           IF R = 99851003
               DISPLAY "  UNTOUCHED" ELSE DISPLAY "  STORED " R END-IF
           DISPLAY "DATE-A3SUM"
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD(851003 7000 3000)
           IF R = 99851003
               DISPLAY "  UNTOUCHED" ELSE DISPLAY "  STORED " R END-IF
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(85365 -400 2100)
           IF R = 1685365
               DISPLAY "DAY-LOW1700 OK"
           ELSE
               DISPLAY "DAY-LOW1700 BAD " R
           END-IF
           DISPLAY "DAY-LOW1699"
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(85365 -401 2100)
           IF R = 1685365
               DISPLAY "  UNTOUCHED" ELSE DISPLAY "  STORED " R END-IF
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(85365 8299 1700)
           IF R = 9985365
               DISPLAY "DAY-HIGH9999 OK"
           ELSE
               DISPLAY "DAY-HIGH9999 BAD " R
           END-IF
           DISPLAY "DAY-HIGH10000"
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(85365 8300 1700)
           IF R = 9985365
               DISPLAY "  UNTOUCHED" ELSE DISPLAY "  STORED " R END-IF
           STOP RUN.
       END PROGRAM PB311R6.
