*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb254_total_integer_arguments
*> rules: [RV-15.90.4-1, RV-15.91.4-1]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB254 — ISO §2023:15.90 TEST-DATE-YYYYMMDD / §2023:15.91 TEST-DAY-YYYYDDD are TOTAL over the
      *> integers, and this program pins the half that had no coverage: r1a's UPPER bound, on every
      *> carrier an integer argument can arrive on, WITH EC-ARGUMENT-FUNCTION CHECKING ON.
      *>
      *> THE RULE. §2023:15.90.3 AR1 and §2023:15.91.3 AR1 are each one sentence — "Argument-1 shall be an
      *> integer" — and place NO constraint on the value. §2023:15.90.4 RV1a returns 1 "if the value of
      *> argument-1 is less than 16 010 000 or greater than 99 999 999" and §2023:15.91.4 RV1a returns 1
      *> outside 1 601 000..9 999 999; both are CATCH-ALLS, so every integer has a defined verdict.
      *> §2023:15.3's closing paragraph sets EC-ARGUMENT-FUNCTION only when evaluating an argument
      *> "results in an incorrect value for that argument or for the returned value according to the
      *> rules specified in the function definition" — here there is no such value, so a conforming
      *> program may pass any integer and must get a verdict, never an abort.
      *>
      *> THE WITNESSES are all conforming: §2023:8.3.3.3.2 requires fixed-point numeric literals of 1
      *> through 31 digits to be accepted, so T3's 19-digit literal is legal source; an integer data item of
      *> 19 and of 31 digits; the arithmetic-expression form (§2023:15.3 argument type 6) that PB22
      *> documents reaching the intake intact.  The FLOATING-POINT carrier is deliberately NOT here:
      *> §2023:15.3 type 6 admits "an integer data item or an always-integral arithmetic expression" and a
      *> floating-point item is neither, so kb/Work PB248 refuses it under strict (COBOL1627).  The float
      *> twins are reachable only under --permissive, and their r1a verdict is witnessed there, in
      *> FloatIntegerArgumentPermissiveTests (the home PB248 made for exactly this).
      *>
      *> ARMED, NOT ASSUMED. A checking-ON leg proves nothing if the directive is inert, so ARMED
      *> deliberately raises the condition from a function whose argument rules DO bound the value —
      *> §2023:15.5.2's integer date form, where an out-of-range argument really is an incorrect value —
      *> and the declarative reports it. Every leg after it runs under the same armed directive.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB254TOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2    PIC 9(2).
       01 BIG19 PIC 9(19) VALUE 9999999999999999999.
       01 B31   PIC 9(31) VALUE
           1234567890123456789012345678901.
       01 P18   PIC 9(18) VALUE 184467440737115466.
       01 ES    PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           DISPLAY "ARMED=" ES.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> ARMED — INTEGER-OF-DAY's argument-1 must be in §2023:15.5.2 integer date form, so BIG19 IS an
      *> incorrect value and §2023:15.3 sets the condition; the aborted COMPUTE stores nothing, so R2
      *> still shows the 99 preset. This is the control: if the directive were inert the declarative
      *> would not report and A0 would not be 99.
           MOVE 99 TO R2
           COMPUTE R2 = FUNCTION INTEGER-OF-DAY(BIG19)
           DISPLAY "A0=" R2
      *> ── §2023:15.90.4 RV1a, the UPPER half ──────────────────────────────────────────────
      *> T1: 100 000 000 is greater than 99 999 999 → 1.
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(100000000)
           DISPLAY "T1=" R2
      *> T2: the boundary is EXCLUSIVE — 99 999 999 is NOT greater than 99 999 999, so r1a does not
      *> fire and the chain falls to r1b: MOD(99999999 10000) = 9999, greater than 1299 → 2.
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(99999999)
           DISPLAY "T2=" R2
      *> T3: a 19-digit LITERAL, above 9 223 372 036 854 775 807 → r1a → 1.
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(9999999999999999999)
           DISPLAY "T3=" R2
      *> T4/T5: the same value as a 19-digit and as a 31-digit DATA ITEM → 1.
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(BIG19)
           DISPLAY "T4=" R2
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(B31)
           DISPLAY "T5=" R2
      *> T6: the §2023:15.3 type-6 arithmetic-expression witness — 184467440737115466 * 100 + 62 is
      *> 18 446 744 073 711 546 662 = 2**64 + 1 995 046, PB22's own documented shape → 1.
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(P18 * 100 + 62)
           DISPLAY "T6=" R2
      *> ── §2023:15.91.4 RV1a, the UPPER half ──────────────────────────────────────────────
      *> U1: 10 000 000 is greater than 9 999 999 → 1.
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(10000000)
           DISPLAY "U1=" R2
      *> U2: the boundary is EXCLUSIVE — 9 999 999 passes r1a, then r1b: MOD(9999999 1000) = 999 and
      *> year 9999 is not divisible by 4, so the year has 365 days and 999 exceeds it → 2.
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(9999999)
           DISPLAY "U2=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(9999999999999999999)
           DISPLAY "U3=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(BIG19)
           DISPLAY "U4=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(B31)
           DISPLAY "U5=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(P18 * 100 + 62)
           DISPLAY "U6=" R2
           STOP RUN.
       END PROGRAM PB254TOT.
*>--- test
*> id: intrinsics_test_validators
*> rules: [RV-15.90.4-1, RV-15.91.4-1, RV-15.93.4-1, FMT-15.91.2, FMT-15.93.2, FMT-15.94.2, FMT-15.90.2]
*> accept: [2002]
*> portable: unverified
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
       PROCEDURE DIVISION.
       MAIN.
      *> ── TEST-DATE-YYYYMMDD (§2023:15.90.4 RV1a-d; D.31.3.8) ──
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20240229)
           DISPLAY "D1=" R2
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(16001231)
           DISPLAY "D2=" R2
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20241301)
           DISPLAY "D3=" R2
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20240001)
           DISPLAY "D4=" R2
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20230229)
           DISPLAY "D5=" R2
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(20240431)
           DISPLAY "D6=" R2
      *> Chain precedence: the year check fires before month/day (16000230 -> 1, not 2).
           COMPUTE R2 = FUNCTION TEST-DATE-YYYYMMDD(16000230)
           DISPLAY "D7=" R2
      *> ── TEST-DAY-YYYYDDD (§2023:15.91.4 RV1a-c; D.31.3.9 — no code 3) ──
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2024366)
           DISPLAY "J1=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2023366)
           DISPLAY "J2=" R2
      *> The Gregorian century rule: 1900 is NOT leap; 2000 (÷400) IS.
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(1900366)
           DISPLAY "J3=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2000366)
           DISPLAY "J4=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(1600100)
           DISPLAY "J5=" R2
           COMPUTE R2 = FUNCTION TEST-DAY-YYYYDDD(2024000)
           DISPLAY "J6=" R2
      *> ── TEST-NUMVAL (§2023:15.93.4 RV1a/r1b/r1c over the §2023:15.67.3 formats) ──
           COMPUTE R2 = FUNCTION TEST-NUMVAL("123.45")
           DISPLAY "N1=" R2
      *> r2 of §2023:15.67.3: embedded spaces BEFORE the first digit are ignored.
           COMPUTE R2 = FUNCTION TEST-NUMVAL(" + 12 ")
           DISPLAY "N2=" R2
      *> Trailing CR/DB in any case combination (format B).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("123cr")
           DISPLAY "N3=" R2
      *> 'digit [. [digit]]' — a trailing decimal point with no fraction is VALID.
           COMPUTE R2 = FUNCTION TEST-NUMVAL("5.")
           DISPLAY "N4=" R2
      *> The verbatim §2023:15.93.4 RV1b sub-note-1 example: "0 1" -> 3 (the first NON-space after the spaces).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("0 1")
           DISPLAY "N5=" R2
      *> A comma is not a NUMVAL character (no DECIMAL-POINT IS COMMA here).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("1,234")
           DISPLAY "N6=" R2
      *> The second decimal point is the first character in error.
           COMPUTE R2 = FUNCTION TEST-NUMVAL("1.2.3")
           DISPLAY "N7=" R2
      *> r1c: all-spaces -> LENGTH+1 (NOT the position of a space).
           COMPUTE R2 = FUNCTION TEST-NUMVAL("    ")
           DISPLAY "N8=" R2
      *> r1c NOTE's verbatim incomplete example: " +." -> LENGTH(3)+1.
           COMPUTE R2 = FUNCTION TEST-NUMVAL(" +.")
           DISPLAY "N9=" R2
      *> r1b sub-note 2: the 32nd digit under native arithmetic (40 all-'1' digits).
           COMPUTE R2 = FUNCTION TEST-NUMVAL(W40)
           DISPLAY "N10=" R2
      *> ── TEST-NUMVAL-C (§2023:15.94.4 over the §2023:15.68.3 formats; injected default currency '$') ──
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$1,234.56")
           DISPLAY "C1=" R2
      *> Format A: the sign precedes the currency.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("-$123.45")
           DISPLAY "C2=" R2
      *> Format B: currency + digits + trailing CR.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$123.45CR")
           DISPLAY "C3=" R2
      *> Currency-then-sign matches NEITHER format: '-' at position 2 is first in error.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$-123")
           DISPLAY "C4=" R2
      *> The currency precedes the digits in BOTH formats: a trailing '$' is in error at position 5.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("1234$")
           DISPLAY "C5=" R2
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("$12X4")
           DISPLAY "C6=" R2
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("0 1")
           DISPLAY "C7=" R2
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("   ")
           DISPLAY "C8=" R2
      *> Grouping groups are ARBITRARY-length digit runs (r4a 'digit [, digit]…' — no 3-digit rule).
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("1,23,4.5")
           DISPLAY "C9=" R2
      *> §2023:15.68.3 AR4a: the argument-2 currency matches character for character ('usd' vs 'USD' fails at 1)…
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("usd 12", "USD")
           DISPLAY "C10=" R2
      *> …and r4f: ANYCASE folds the currency match.
           COMPUTE R2 = FUNCTION TEST-NUMVAL-C("usd 12", "USD", ANYCASE)
           DISPLAY "C11=" R2
           GOBACK.
END PROGRAM P11TESTVAL.
