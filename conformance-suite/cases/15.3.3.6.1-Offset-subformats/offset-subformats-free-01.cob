*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb11_datetime_format_grammar
*> rules: [GR-15.3.3.6.1-1, GR-15.3.3.6.1-2, GR-15.3.3.6.1-3, AR-15.39.3-2, RV-15.39.4-1, AR-15.40.3-2, AR-15.41.3-2, AR-15.41.3-6, AR-15.48.3-2, AR-15.79.3-2, FMT-15.41.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB11 - the ISO 15.3.1-15.3.4 date/time FORMAT grammar is now RECOGNISED, not merely spot-checked.
      *> 15.39.3 r2 requires a DATE format, 15.41.3 r2 a TIME format and 15.40.3 r2 a COMBINED one. Nothing
      *> asked that question before: CobolDate.Tokenize validated character CLASSES and field WIDTHS, so any
      *> string assembled from legal subfields was accepted and the function FABRICATED a value -
      *> FORMATTED-DATE("hhmmss" ...) returned "000000".
      *>
      *> This pins the ACCEPT side: every one of the six date formats 15.3.1.1 enumerates, the common-time
      *> shapes of 15.3.3.1/15.3.3.2, the UTC and offset forms of 15.3.3.5/15.3.3.6, and both combined forms
      *> of 15.3.4. The reject side is the negative corpus (pb11-*), because a recognizer that accepts
      *> everything would pass this file and still be wrong.
      *>
      *> Integer date 100000 is 1874-10-16 (15.5.2 puts day 1 at 1601-01-01), which is day 289 of 1874 and
      *> falls in week 42 on a Friday - so the ordinal and week forms are cross-checks on each other, not three
      *> independent assertions of the same thing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB11FMTGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(22).
       PROCEDURE DIVISION.
      *> 15.3.1.2 calendar, basic and extended
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 100000) TO T
           DISPLAY "CAL-B=" T
           MOVE FUNCTION FORMATTED-DATE("YYYY-MM-DD" 100000) TO T
           DISPLAY "CAL-E=" T
      *> 15.3.1.4 ordinal, basic and extended
           MOVE FUNCTION FORMATTED-DATE("YYYYDDD" 100000) TO T
           DISPLAY "ORD-B=" T
           MOVE FUNCTION FORMATTED-DATE("YYYY-DDD" 100000) TO T
           DISPLAY "ORD-E=" T
      *> 15.3.1.6 week, basic and extended
           MOVE FUNCTION FORMATTED-DATE("YYYYWwwD" 100000) TO T
           DISPLAY "WK-B=" T
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D" 100000) TO T
           DISPLAY "WK-E=" T
      *> 15.3.3.1/15.3.3.2 common time: integer and fractional seconds, basic and extended
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 3600) TO T
           DISPLAY "T-B=" T
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss.ss" 3600) TO T
           DISPLAY "T-EF=" T
      *> 15.3.3.5 UTC, 15.3.3.6 offset (extended offset subformat pairs with the extended common part)
           MOVE FUNCTION FORMATTED-TIME("hhmmssZ" 3600) TO T
           DISPLAY "T-UTC=" T
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss+hh:mm" 3600 60) TO T
           DISPLAY "T-OFF=" T
      *> 15.3.4 combined: basic with basic, extended with extended
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" 100000 3600) TO T
           DISPLAY "DT-B=" T
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss" 100000 3600) TO T
           DISPLAY "DT-E=" T
      *> ---- THE VALUE RULES (PB11's second half) ----
      *> 15.41.3 r6 / 15.40.3 r7 - the offset argument may be OMITTED for a UTC or offset format, and the
      *> function is then "evaluated as though 0 were specified". This is the CONVERSE of r5/r6 and is LEGAL;
      *> the COBOL1633 screen is deliberately one-sided so it cannot reject these.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 3600) TO T
           DISPLAY "OMIT-OFF=" T
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" 100000 3600) TO T
           DISPLAY "OMIT-DT-UTC=" T
      *> 15.41.3 r4 / 15.40.3 r5 - the magnitude of the offset shall be <= 1439. The BOUNDARY is legal, and the
      *> NOTE explains why it is that number: 1439 minutes is 23 hours 59 minutes, one minute less than a day -
      *> which is exactly what it renders as.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 3600 1439) TO T
           DISPLAY "OFF-MAX=" T
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 3600 -1439) TO T
           DISPLAY "OFF-MIN=" T
      *> 15.41.3 r3 / 15.40.3 r4 - the seconds argument shall be a value in STANDARD NUMERIC TIME FORM, whose
      *> range 7.3.17 r5 fixes at 0 <= v < 86,400 under LEAP-SECOND OFF (the only mode this compiler supports).
      *> 86399 is the last legal value; 100000 seconds is about 27.7 hours and used to FABRICATE hh=27 with no
      *> exception condition. It now takes the 15.3 EC-ARGUMENT-FUNCTION default result.
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86399) TO T
           DISPLAY "SEC-MAX=" T
           MOVE SPACES TO T
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 100000) TO T
           DISPLAY "SEC-OVER=[" T "]"
           GOBACK.
END PROGRAM PB11FMTGRAM.
*>--- test
*> id: formatted_datetime
*> rules: [GR-15.3.3.6.1-1, RV-15.17.4-1, RV-15.38.4-1, RV-15.39.4-1, RV-15.41.4-2, RV-15.41.4-3, RV-15.48.4-1, RV-15.79.4-1, AR-15.92.3-2, RV-15.92.4-1, RV-15.95.4-1, FMT-15.17.2, FMT-15.38.2, FMT-15.39.2, FMT-15.48.2, FMT-15.79.2, FMT-15.92.2, FMT-15.95.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:15.17/§2023:15.38-§2023:15.41/§2023:15.48/§2023:15.69/§2023:15.79/§2023:15.92/§2023:15.95 — the COBOL-2014 date/time + number
      *> intrinsics. Integer date 153569 = 2021-06-16 (§2023:15.5.2 epoch 1601-01-01=1); 45296 s = 12:34:56.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ID     PIC 9(7)  VALUE 153569.
       01 WS-SEC    PIC 9(5)  VALUE 45296.
       01 WS-CDT    PIC Z(6)9.9(5).
       01 WS-R      PIC X(30).
       01 WS-N      PIC +9(9).
       01 WS-IOFD PIC X(10).
       01 WS-F      PIC +9(5).9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD", WS-ID) TO WS-R.
           DISPLAY "D1=" WS-R.
           MOVE FUNCTION FORMATTED-DATE("YYYY-MM-DD", WS-ID) TO WS-R.
           DISPLAY "D2=" WS-R.
           MOVE FUNCTION FORMATTED-DATE("YYYYDDD", WS-ID) TO WS-R.
           DISPLAY "D3=" WS-R.
           MOVE FUNCTION FORMATTED-DATE("YYYY-Www-D", WS-ID) TO WS-R.
           DISPLAY "D4=" WS-R.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss", WS-SEC) TO WS-R.
           DISPLAY "T1=" WS-R.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ssZ", WS-SEC, 120) TO WS-R.
           DISPLAY "T2=" WS-R.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm", WS-SEC, 120) TO WS-R.
           DISPLAY "T3=" WS-R.
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss", WS-ID,
               WS-SEC) TO WS-R.
           DISPLAY "DT=" WS-R.
           MOVE FUNCTION COMBINED-DATETIME(WS-ID, WS-SEC) TO WS-CDT.
           DISPLAY "CDT=" WS-CDT.
           MOVE "2021-06-16" TO WS-IOFD.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYY-MM-DD",
               WS-IOFD) TO WS-N.
           DISPLAY "IOF=" WS-N.
           MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME("hh:mm:ss",
               "12:34:56") TO WS-N.
           DISPLAY "SFT=" WS-N.
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD",
               "20051314") TO WS-N.
           DISPLAY "TF1=" WS-N.
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD",
               "15990316") TO WS-N.
           DISPLAY "TF2=" WS-N.
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss",
               FUNCTION FORMATTED-CURRENT-DATE("YYYY-MM-DDThh:mm:ss"))
               TO WS-N.
           DISPLAY "FCD=" WS-N.
           MOVE FUNCTION NUMVAL-F("1.5E+3") TO WS-F.
           DISPLAY "NVF=" WS-F.
           MOVE FUNCTION TEST-NUMVAL-F("0 1E+2") TO WS-N.
           DISPLAY "TNF=" WS-N.
           GOBACK.
       END PROGRAM FMTDT.
*>--- test
*> id: pb23_week_date_beyond_integer_date_form
*> rules: [GR-15.3.3.6.1-3, AR-15.48.3-4, AR-15.48.3-5, RV-15.48.4-1, AR-15.79.3-5, RV-15.92.4-1, FMT-15.92.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 15.5.2 - "A value in integer date form ... shall be greater than zero
      *> and shall be less than or equal to the value of FUNCTION INTEGER-OF-DATE
      *> (99991231), which is 3,067,671."
      *>
      *> A WEEK DATE CAN SATISFY EVERY SUBFIELD RULE AND STILL HAVE NO INTEGER DATE
      *> FORM (fix-queue PB23). 15.3.1.7 requires only: year 1601-9999, week 01-52
      *> (01-53 in a long ISO year), day-of-week 1-7. But 9999-12-31 IS ISO
      *> 9999-W52-5, so 9999-W52-6 and 9999-W52-7 are 10000-01-01 and 10000-01-02.
      *> Both pass every subfield check; neither has an integer date form. The
      *> window is TWO days, not one.
      *>
      *> IT THREW A RAW CLR ArgumentOutOfRangeException OUT OF THREE INTRINSICS.
      *> ISOWeek.ToDateTime overflowed inside the SHARED analyzer, so
      *> TEST-FORMATTED-DATETIME and SECONDS-FROM-FORMATTED-TIME crashed too - not
      *> just INTEGER-OF-FORMATTED-DATE. 15.3 rule 14 permits only
      *> EC-ARGUMENT-FUNCTION or the implementor-defined result, never a CLR fault.
      *>
      *> THE THREE FUNCTIONS MUST NOT AGREE, AND THAT IS THE POINT:
      *> - INTEGER-OF-FORMATTED-DATE must raise. 15.48.4 r1 makes its result "the
      *>   integer date form equivalent", and past 15.5.2's ceiling there is none,
      *>   so rule 14's "incorrect value ... FOR THE RETURNED VALUE" arm applies.
      *> - TEST-FORMATTED-DATETIME must return ZERO. 15.92.1 tests validity
      *>   "according to the specified format"; 15.92.4 requires any non-zero answer
      *>   to be "the ordinal character position at which the first error ... was
      *>   detected" - and no CHARACTER here is in error. The identical '6' in
      *>   "2009W526" is valid, so there is no position to report.
      *> - SECONDS-FROM-FORMATTED-TIME must return its seconds: 15.79.4 reads the
      *>   TIME subfields, which do not depend on the date.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB23WEEKMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N  PIC 9(7) VALUE 0.
       01 W-WD PIC X(8).
       01 W-WD10 PIC X(10).
       01 W-WD23 PIC X(22).
       01 W-T  PIC 9(2) VALUE 0.
       01 W-S  PIC 9(5) VALUE 0.
       01 W-F  PIC 9(5).99 VALUE 0.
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
      *> The LAST representable week date: 9999-W52-5 = 9999-12-31 = 3,067,671,
      *> which is 15.5.2's stated maximum exactly. No EC.
           DISPLAY "1-W52-5-LAST-REPRESENTABLE".
           MOVE "9999W525" TO W-WD.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYWwwD" W-WD)
               TO W-N.
           DISPLAY "  " W-N.
      *> The two days past it. Each raises; RESUME leaves W-N untouched, so the
      *> printed value is still the previous one - CAUGHT is the assertion.
           DISPLAY "2-W52-6-NO-INTEGER-DATE-FORM".
           MOVE "9999W526" TO W-WD.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYWwwD" W-WD)
               TO W-N.
           DISPLAY "3-W52-7-NO-INTEGER-DATE-FORM".
           MOVE "9999W527" TO W-WD.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYWwwD" W-WD)
               TO W-N.
      *> The extended week format reaches the same arithmetic - a second format,
      *> not a second defect, and it crashed identically before the fix.
           DISPLAY "4-EXTENDED-FORMAT-SAME".
           MOVE "9999-W52-7" TO W-WD10.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYY-Www-D" W-WD10)
               TO W-N.
      *> TEST-FORMATTED-DATETIME says VALID for the very value that has no integer
      *> date form. A CAUGHT here would mean the wrong-stage reading won.
           DISPLAY "5-TEST-SAYS-VALID".
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD" "9999W526") TO W-T.
           DISPLAY "  " W-T.
      *> ...and still reports the right POSITION for data that is genuinely wrong:
      *> week 53 in a common ISO year, detectable at the second week digit.
           DISPLAY "6-TEST-STILL-CATCHES-BAD-WEEK".
           MOVE FUNCTION TEST-FORMATTED-DATETIME("YYYYWwwD" "9999W531") TO W-T.
           DISPLAY "  " W-T.
      *> The time subfields are unaffected by an unrepresentable date:
      *> 10*3600 + 11*60 + 12 = 36672.
           DISPLAY "7-SECONDS-UNAFFECTED".
           MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME("YYYYWwwDThhmmss"
               "9999W527T101112") TO W-S.
           DISPLAY "  " W-S.
      *> INTEGER-OF-FORMATTED-DATE still raises for genuinely INVALID data - the
      *> other arm of the same function, so the new arm did not displace it.
           DISPLAY "8-INVALID-WEEK-STILL-RAISES".
           MOVE "9999W531" TO W-WD.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYWwwD" W-WD)
               TO W-N.
      *> The calendar path's own maximum, as the control: same 3,067,671, no EC.
           DISPLAY "9-CALENDAR-MAX-CONTROL".
           MOVE "99991231" TO W-WD.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" W-WD)
               TO W-N.
           DISPLAY "  " W-N.
      *> THE STANDARD'S OWN WORKED EXAMPLES (Annex D.31.5.8 / D.31.5.9), which no
      *> test exercised: a COMBINED format must give the SAME answer as its date-
      *> only or time-only half, because 15.48.4's NOTE says the time portion "is
      *> validated ... but if valid does not impact the returned value", and
      *> 15.79.4's counterpart says the same of the date portion. Until now that
      *> NOTE was honoured by construction and verified by code reading only - and
      *> it is exactly the leg that faulted, since a purely TIME-side question was
      *> computing a date.
           DISPLAY "10-D31.5.8-DATE-ONLY".
           MOVE "19950215" TO W-WD.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" W-WD)
               TO W-N.
           DISPLAY "  " W-N.
           DISPLAY "11-D31.5.8-COMBINED-SAME".
           MOVE "19950215T05142781+0500" TO W-WD23.
           MOVE FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDDThhmmss.ss+hhmm"
               W-WD23) TO W-N.
           DISPLAY "  " W-N.
           DISPLAY "12-D31.5.9-TIME-ONLY".
           MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss.ss+hhmm"
               "05142781+0500") TO W-F.
           DISPLAY "  " W-F.
           DISPLAY "13-D31.5.9-COMBINED-SAME".
           MOVE FUNCTION SECONDS-FROM-FORMATTED-TIME("YYYYMMDDThhmmss.ss+hhmm"
               "19950215T05142781+0500") TO W-F.
           DISPLAY "  " W-F.
           GOBACK.
END PROGRAM PB23WEEKMAX.
