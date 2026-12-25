*>--- conformance-case
*> id: intrinsics_test_validators
*> rules: [RV-15.90.4-1, RV-15.91.4-1, RV-15.93.4-1, FMT-15.91.2, FMT-15.93.2, FMT-15.94.2,
*>    FMT-15.90.2, 2002-FMT-15.73.1, 2002-RV-15.73.3-1, 2002-FMT-15.74.1, 2002-RV-15.74.3-1,
*>    2002-FMT-15.75.1, 2002-FMT-15.76.1, 2014-RV-15.86.3-1,
*>    2014-RV-15.87.3-1, 2014-RV-15.6-T22.77, 2014-RV-15.6-T22.78,
*>    2014-AR-15.87.2-1, 2014-RV-15.83.3-1, 2014-RV-15.84.3-1,
*>    2014-FMT-15.83.1, 2014-FMT-15.84.1, 2014-FMT-15.86.1,
*>    2014-FMT-15.87.1, 2002-RV-15.5-T22.68, 2002-RV-15.5-T22.69,
*>    2002-RV-15.75.3-1, 2002-RV-15.76.3-1, 2002-AR-15.55.2-5,
*>    2014-AR-15.63.2-5]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> ISO §2023:15.90 TEST-DATE-YYYYMMDD / §2023:15.91 TEST-DAY-YYYYDDD / §2023:15.93 TEST-NUMVAL / §2023:15.94 and NUMVAL-C
      *> TEST-NUMVAL-C — the validator quartet (P11 Step 6). Values hand-derived in
      *> docs/rearchitecture/PHASE-11-scout-notes.md (spec:validators): the date verdicts are if/else-if
      *> CHAINS (year before month before day — 16000230 is 1, not 2; TEST-DAY has NO code 3, D.31.3.8/9);
      *> the NUMVAL verdicts have THREE legs — 0 (r1a) / the first-error position (r1b, incl. the verbatim
      *> "0 1"→3 embedded-space sub-note and the 32nd-digit native cap) / LENGTH+1 (r1c — zero-length,
      *> all-spaces, incomplete like " +."). No SPECIAL-NAMES CURRENCY, so the injected §2023:15.68.3-r3
      *> compilation-unit currency is the default '$'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11TESTVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2 PIC 9(2).
       01 W40 PIC X(40) VALUE ALL "1".
       01  R2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
      *> ── TEST-DATE-YYYYMMDD (§2023:15.90.4 RV1a-d; D.31.3.8) ──
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20240229)
           MOVE R2 TO R2-E
           DISPLAY "D1=" R2-E
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(16001231)
           MOVE R2 TO R2-E
           DISPLAY "D2=" R2-E
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20241301)
           MOVE R2 TO R2-E
           DISPLAY "D3=" R2-E
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20240001)
           MOVE R2 TO R2-E
           DISPLAY "D4=" R2-E
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20230229)
           MOVE R2 TO R2-E
           DISPLAY "D5=" R2-E
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20240431)
           MOVE R2 TO R2-E
           DISPLAY "D6=" R2-E
      *> Chain precedence: the year check fires before month/day (16000230 -> 1, not 2).
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(16000230)
           MOVE R2 TO R2-E
           DISPLAY "D7=" R2-E
      *> ── TEST-DAY-YYYYDDD (§2023:15.91.4 RV1a-c; D.31.3.9 — no code 3) ──
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2024366)
           MOVE R2 TO R2-E
           DISPLAY "J1=" R2-E
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2023366)
           MOVE R2 TO R2-E
           DISPLAY "J2=" R2-E
      *> The Gregorian century rule: 1900 is NOT leap; 2000 (÷400) IS.
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(1900366)
           MOVE R2 TO R2-E
           DISPLAY "J3=" R2-E
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2000366)
           MOVE R2 TO R2-E
           DISPLAY "J4=" R2-E
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(1600100)
           MOVE R2 TO R2-E
           DISPLAY "J5=" R2-E
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2024000)
           MOVE R2 TO R2-E
           DISPLAY "J6=" R2-E
      *> ── TEST-NUMVAL (§2023:15.93.4 RV1a/r1b/r1c over the §2023:15.67.3 formats) ──
           COMPUTE R2 = FUNCTION TEST-NUMVAL("123.45")
           MOVE R2 TO R2-E
           DISPLAY "N1=" R2-E
      *> r2 of §2023:15.67.3: embedded spaces BEFORE the first digit are ignored.
           COMPUTE R2 = FUNCTION TEST-NUMVAL(" + 12 ")
           MOVE R2 TO R2-E
           DISPLAY "N2=" R2-E
      *> Trailing CR/DB in any case combination (format B).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("123cr")
           MOVE R2 TO R2-E
           DISPLAY "N3=" R2-E
      *> 'digit [. [digit]]' — a trailing decimal point with no fraction is VALID.
           COMPUTE R2 = FUNCTION TEST-NUMVAL("5.")
           MOVE R2 TO R2-E
           DISPLAY "N4=" R2-E
      *> The verbatim §2023:15.93.4 RV1b sub-note-1 example: "0 1" -> 3 (the first NON-space after the spaces).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("0 1")
           MOVE R2 TO R2-E
           DISPLAY "N5=" R2-E
      *> A comma is not a NUMVAL character (no DECIMAL-POINT IS COMMA here).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("1,234")
           MOVE R2 TO R2-E
           DISPLAY "N6=" R2-E
      *> The second decimal point is the first character in error.
           COMPUTE R2 = FUNCTION TEST-NUMVAL("1.2.3")
           MOVE R2 TO R2-E
           DISPLAY "N7=" R2-E
      *> r1c: all-spaces -> LENGTH+1 (NOT the position of a space).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("    ")
           MOVE R2 TO R2-E
           DISPLAY "N8=" R2-E
      *> r1c NOTE's verbatim incomplete example: " +." -> LENGTH(3)+1.
           COMPUTE R2 = FUNCTION TEST-NUMVAL(" +.")
           MOVE R2 TO R2-E
           DISPLAY "N9=" R2-E
      *> r1b sub-note 2: the 32nd digit under native arithmetic (40 all-'1' digits).
           COMPUTE R2 = FUNCTION TEST-NUMVAL(W40)
           MOVE R2 TO R2-E
           DISPLAY "N10=" R2-E
      *> ── TEST-NUMVAL-C (§2023:15.94.4 over the §2023:15.68.3 formats; injected default currency '$') ──
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$1,234.56")
           MOVE R2 TO R2-E
           DISPLAY "C1=" R2-E
      *> Format A: the sign precedes the currency.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("-$123.45")
           MOVE R2 TO R2-E
           DISPLAY "C2=" R2-E
      *> Format B: currency + digits + trailing CR.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$123.45CR")
           MOVE R2 TO R2-E
           DISPLAY "C3=" R2-E
      *> Currency-then-sign matches NEITHER format: '-' at position 2 is first in error.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$-123")
           MOVE R2 TO R2-E
           DISPLAY "C4=" R2-E
      *> The currency precedes the digits in BOTH formats: a trailing '$' is in error at position 5.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("1234$")
           MOVE R2 TO R2-E
           DISPLAY "C5=" R2-E
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$12X4")
           MOVE R2 TO R2-E
           DISPLAY "C6=" R2-E
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("0 1")
           MOVE R2 TO R2-E
           DISPLAY "C7=" R2-E
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("   ")
           MOVE R2 TO R2-E
           DISPLAY "C8=" R2-E
      *> Grouping groups are ARBITRARY-length digit runs (r4a 'digit [, digit]…' — no 3-digit rule).
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("1,23,4.5")
           MOVE R2 TO R2-E
           DISPLAY "C9=" R2-E
      *> §2023:15.68.3 AR4a: the argument-2 currency matches character for character ('usd' vs 'USD' fails at 1)…
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("usd 12", "USD")
           MOVE R2 TO R2-E
           DISPLAY "C10=" R2-E
      *> …and r4f: ANYCASE folds the currency match.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("usd 12", "USD", ANYCASE)
           MOVE R2 TO R2-E
           DISPLAY "C11=" R2-E
           STOP RUN.
