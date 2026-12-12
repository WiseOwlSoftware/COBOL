*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_fdt_returned_value_combination
*> rules: [RV-15.40.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.40.4 RV1 - "The returned value is a representation of the
      *> date contained in argument-2 combined with the time contained in
      *> argument-3 according to the format in argument-1."
      *>
      *> THE RULE HAS THREE MOVING PARTS AND THE FORMAT DRIVES ALL OF THEM,
      *> so ONE date and ONE seconds value are run through every combined
      *> format shape §2023:15.3.3.7 admits: "A basic combined date and time
      *> format consists of a basic date format followed by an uppercase 'T'
      *> character followed by a basic time format ... An extended combined
      *> date and time format consists of an extended date format, followed
      *> by an uppercase 'T' character, followed by an extended time format."
      *> §2023:15.3.1.1's six date formats supply both halves of the date column -
      *> calendar, ordinal and week - which no existing FORMATTED-DATETIME
      *> golden exercised beyond the calendar pair.
      *>
      *> Derivations, all from the rule text.
      *>   §2023:15.5.2 - integer date 1 is 1601-01-01, so 143951 is 143950 days
      *>     later: 1995-02-15. §2023:15.3.1.2 renders that as 19950215.
      *>   §2023:15.3.1.5 - the day-of-year subfield: February 15 is day 31+15 =
      *>     046 of 1995 (a common year), so 1995046 / 1995-046.
      *>   §2023:15.3.1.7 - "The first week of a given year is the week that
      *>     includes January 4 of that year." January 4 1995 is a
      *>     Wednesday, so week 01 runs Monday January 2 to Sunday January 8.
      *>     February 15 is 44 days after January 2 = 6 whole weeks + 2 days,
      *>     hence week 07, and it is a Wednesday, which §2023:15.3.1.7 numbers 3
      *>     ("1 through 7 inclusive, representing Monday through Sunday").
      *>     So 1995W073 / 1995-W07-3.
      *>     ANNEX D.31.5.2's table prints 1995W063 for this same date.
      *>     That row contradicts §2023:15.3.1.7's own arithmetic and the annex
      *>     is informative; the normative rule is what is asserted here.
      *>     D.31.5.2 is NOT used as an oracle for any value in this file.
      *>   §2023:15.5.5 - 45296 seconds past midnight is 12:34:56 (12*3600 +
      *>     34*60 + 56). Every shape leg below carries that one time and
      *>     that one date, so the legs differ in the FORMAT and in nothing
      *>     else - and the four shapes the 2014 twin also renders
      *>     (l1_fdt_rules_2014 ORD-B / WK-B / ORD-E / WK-E) assert the
      *>     identical characters, which makes the pair a cross-check.
      *>
      *> WHY THE SHAPE LEGS CARRY AN INTEGER SECONDS VALUE. Nothing in
      *> §2023:15.3, §2023:15.5.5 or §2023:15.40.4 says how precision in EXCESS of the
      *> format's own seconds subfield is disposed of; truncation and
      *> rounding are both admissible under that text, so a fractional
      *> argument rendered into an integer-seconds format would pin an
      *> implementation-defined value rather than a derived one. Every
      *> fractional value used below is therefore EXACT at its own width.
      *>   §2023:15.3.3.2 - the fraction renders at the format's own 's' width,
      *>     and "the decimal separator does not appear in the data
      *>     associated with a BASIC common time format with fractional
      *>     seconds representation" while "the two colon characters and
      *>     the decimal separator appear" in the EXTENDED one. SF =
      *>     18867.812479168304 is 05:14:27.812479168304 (§2023:15.5.5); at TWO
      *>     fraction digits truncation and rounding agree on 81, so
      *>     FRAC2-B and FRAC2-E are determined by the text alone. At FOUR
      *>     digits they do not agree (8124 vs 8125), so the four-digit leg
      *>     uses SF4 = 18867.8124, which carries no excess precision and
      *>     renders 0514278124 from §2023:15.3.3.2 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R   PIC X(40).
       01 D   PIC 9(7) VALUE 143951.
       01 S   PIC 9(5) VALUE 45296.
       01 SF  PIC 9(5)V9(12) VALUE 18867.812479168304.
       01 SF4 PIC 9(5)V9(4) VALUE 18867.8124.
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:15.3.1.2 basic calendar + §2023:15.3.3.1 basic integer-seconds time.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D S) TO R
           DISPLAY "CAL-B=" R
      *> §2023:15.3.1.4 basic ordinal date.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYDDDThhmmss" D S) TO R
           DISPLAY "ORD-B=" R
      *> §2023:15.3.1.6 basic week date - the 'W' appears in the data.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYWwwDThhmmss" D S) TO R
           DISPLAY "WK-B=" R
      *> The extended half of each pair; §2023:15.3.3.1 puts the two colons in the
      *> data and §2023:15.3.1.2/§2023:15.3.1.4/§2023:15.3.1.6 the hyphens.
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss" D S)
               TO R
           DISPLAY "CAL-E=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-DDDThh:mm:ss" D S)
               TO R
           DISPLAY "ORD-E=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-Www-DThh:mm:ss" D S)
               TO R
           DISPLAY "WK-E=" R
      *> §2023:15.3.3.2 fractional seconds: the width is the format's, and the
      *> basic form's decimal separator is absent from the data.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss.ss" D SF)
               TO R
           DISPLAY "FRAC2-B=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss.ssss"
               D SF4) TO R
           DISPLAY "FRAC4-B=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss.ss"
               D SF) TO R
           DISPLAY "FRAC2-E=" R
           GOBACK.
END PROGRAM L1FDT06.
*>--- test
*> id: l1_fdt_utc_adjust_vs_offset_direct
*> rules: [RV-15.40.4-2, RV-15.40.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.40.4 RV2 and r3 - the two ZONE rules, run over the SAME
      *> three argument values so that the only variable is the format.
      *>   r2: "If the format in argument-1 indicates that the returned value
      *>       is to be expressed in UTC, the time portion of the returned
      *>       value reflects the adjustment of the value in argument-3 by
      *>       the offset in argument-4."
      *>   r3: "If the format in argument-1 indicates that the time is to be
      *>       returned as an offset from UTC, the value in argument-3 is
      *>       reflected directly in the time portion of the returned value,
      *>       and the offset in argument-4 is reflected directly in the
      *>       offset portion of the returned value."
      *> Nothing pinned r3 for FORMATTED-DATETIME before this file: every
      *> existing golden's four-argument call uses a UTC ('Z') format.
      *>
      *> THE DIRECTION OF r2's ADJUSTMENT IS NOT IN r2. §2023:15.3.3.6.1 GR1
      *> supplies it - "A plus sign to indicate that the common time portion
      *> of the data is adjusted DOWNWARD by the offset values to represent
      *> UTC" - and r3 makes a positive argument-4 render with that plus
      *> sign. So a positive offset means UTC = argument-3 minus argument-4,
      *> and the UTC and OFFSET lines below are two renderings of ONE instant
      *> whose time portions must DIFFER by exactly the offset.
      *>
      *> Derivations. §2023:15.5.2: 143951 = 1995-02-15 (no leg rolls the date -
      *> every adjusted value stays inside [0, 86400), which is why the roll
      *> and its §2023:15.5.2 range guard are r25_utc_roll_date_range's subject
      *> and not this file's). §2023:15.5.5: 45296 seconds past midnight is
      *> 12:34:56.
      *>   +300 min = 18000 s: 45296 - 18000 = 27296 = 07:34:56.
      *>   -300 min: 45296 + 18000 = 63296 = 17:34:56.
      *>   +345 min = 20700 s: 45296 - 20700 = 24596 = 06:49:56.
      *>   -345 min: 45296 + 20700 = 65996 = 18:19:56.
      *> §2023:15.3.3.6.1 splits the offset into an offset-hours and an
      *> offset-minutes subfield, so 345 minutes is 05 and 45 - a case a
      *> whole-hour offset cannot distinguish from a bad division. §2023:15.40.3
      *> r5 caps the magnitude at 1439, and its NOTE says why: "The offset
      *> value 1439 represents 23 hours 59 minutes, which is one minute less
      *> than a day" - which is exactly what the boundary lines render.
      *> The last line is Annex D.31.5.7's own worked example, with its
      *> format's four-character year restored (D.31.5.7 prints
      *> "YYMMDDThhmmss.ss+hhmm" and then a returned value beginning 1995,
      *> which §2023:15.3.1.2's eight-character basic calendar date requires);
      *> §2023:15.3.3.2 keeps the basic form's decimal separator out of the data.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(40).
       01 D  PIC 9(7) VALUE 143951.
       01 S  PIC 9(5) VALUE 45296.
       01 SF PIC 9(5)V9(12) VALUE 18867.812479168304.
       PROCEDURE DIVISION.
       MAIN.
      *> r2 - a UTC format ADJUSTS the time portion, both signs.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" D S 300)
               TO R
           DISPLAY "UTC-P300=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" D S -300)
               TO R
           DISPLAY "UTC-M300=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" D S 345)
               TO R
           DISPLAY "UTC-P345=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" D S -345)
               TO R
           DISPLAY "UTC-M345=" R
      *> r3 - an OFFSET format leaves the time portion ALONE and puts the
      *> offset in the offset portion. Same arguments as the four above.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S 300) TO R
           DISPLAY "OFF-P300=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S -300) TO R
           DISPLAY "OFF-M300=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S 345) TO R
           DISPLAY "OFF-P345=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S -345) TO R
           DISPLAY "OFF-M345=" R
      *> §2023:15.40.3 AR5's boundary, both signs - legal, and its NOTE's 23h59m.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S 1439) TO R
           DISPLAY "OFF-PMAX=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss+hhmm"
               D S -1439) TO R
           DISPLAY "OFF-MMAX=" R
      *> The EXTENDED offset subformat carries its own colon (§2023:15.3.3.6.1).
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss+hh:mm"
               D S 345) TO R
           DISPLAY "OFF-E-P345=" R
           MOVE FUNCTION FORMATTED-DATETIME("YYYY-MM-DDThh:mm:ss+hh:mm"
               D S -345) TO R
           DISPLAY "OFF-E-M345=" R
      *> Annex D.31.5.7's worked example (year field corrected per
      *> §2023:15.3.1.2): 143951, 18867.812479168304, +300.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss.ss+hhmm"
               D SF 300) TO R
           DISPLAY "D31-5-7=" R
           GOBACK.
END PROGRAM L1FDT07.
