*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb33_numval_c_format_validation
*> rules: [AR-15.68.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 15.68.3 r4a: "Argument-1 shall have one of the following two
      *> formats" — the sign-before-currency form and the trailing sign/CR/DB
      *> form. 15.3: "If the evaluation of an argument results in an incorrect
      *> value for that argument … the EC-ARGUMENT-FUNCTION exception condition
      *> is set to exist", and when checking is not enabled the same clause
      *> leaves the result implementor-defined.
      *>
      *> NUMVAL-C ENFORCED NEITHER (fix-queue PB33). It stripped the currency and
      *> the grouping separators and delegated to NUMVAL, checking nothing —
      *> while its validating twin TEST-NUMVAL-C (15.94, whose entire job is this
      *> rule) implemented both formats exactly. The validating twin was fixed
      *> and the value-producing one was not.
      *>
      *> ⛔ AND IT WAS NOT MERELY A MISSING DEFAULT: `NUMVAL-C("12$34")` returned
      *> 1234 — a WRONG ANSWER — where TEST-NUMVAL-C correctly reports an error at
      *> position 3. Interior currency is not either format.
      *>
      *> The fix routes NUMVAL-C through TestNumvalC, so the rule has ONE
      *> implementation and the two functions cannot disagree. The digit cap
      *> already worked this way (PB33's landed half); now the whole rule does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB33NUMVALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V99.
       01 T PIC S9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> ── CONFORMING (both 15.68.3 r4a formats) — the value is unchanged. ──
           COMPUTE R = FUNCTION NUMVAL-C("$1,234.5").
           DISPLAY "01-A-FORM=" R.
           COMPUTE R = FUNCTION NUMVAL-C("-$890.05").
           DISPLAY "02-A-SIGNED=" R.
           COMPUTE R = FUNCTION NUMVAL-C("$1,234.5CR").
           DISPLAY "03-B-CR=" R.
           COMPUTE R = FUNCTION NUMVAL-C("$12.34-").
           DISPLAY "04-B-TRAIL=" R.
      *> r4a's grouping is `digit [, digit]…` with NO 3-digit constraint.
           COMPUTE R = FUNCTION NUMVAL-C("$1,23,4.5").
           DISPLAY "05-ODD-GROUPS=" R.
      *> ── NONCONFORMING — 15.3's implementor-defined result with checking OFF.
      *> Each is paired with TEST-NUMVAL-C, which reports the offending position:
      *> the two functions now share ONE validator and cannot disagree. ──
           COMPUTE R = FUNCTION NUMVAL-C("$1,2X4.5").
           COMPUTE T = FUNCTION TEST-NUMVAL-C("$1,2X4.5").
           DISPLAY "06-BADCHAR=" R " POS=" T.
      *> The wrong answer this fix removes: interior currency used to give 1234.
           COMPUTE R = FUNCTION NUMVAL-C("12$34").
           COMPUTE T = FUNCTION TEST-NUMVAL-C("12$34").
           DISPLAY "07-INTERIOR-CUR=" R " POS=" T.
           COMPUTE R = FUNCTION NUMVAL-C("1.2.3").
           COMPUTE T = FUNCTION TEST-NUMVAL-C("1.2.3").
           DISPLAY "08-TWO-DECIMALS=" R " POS=" T.
           GOBACK.
END PROGRAM PB33NUMVALC.
*>--- test
*> id: pb64t6_numvalc_locale
*> rules: [AR-15.68.3-5, RV-15.68.4-3, AR-15.94.3-1, RV-15.94.4-1, FMT-15.94.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB64 T6 — the NUMVAL-C / TEST-NUMVAL-C LOCALE arm (ISO 15.68.3 r5, 15.68.4 r1-r3, 15.94.4; A.4.9 item
      *> 12). The CURRENT locale is the harness-pinned INVARIANT (currency U+00A4, decimal '.', grouping ',',
      *> CurrencyNegativePattern 0 - the PARENTHESES are the negative convention and a bare '-' is a character in
      *> error); US is en-US (int_curr_symbol "USD" - r5b.3 matches its first three characters; ANYCASE folds
      *> ONLY the currency string, r5b.1). Every verdict is a numeric compare or an ASCII display.
      *>   CUR/PARENS - r5 under the current locale; 15.68.4 r3's sign contract (parens negative, '-' in error).
      *>   INTCURR/ANYCASE - r5b.3's international form, with and without the case fold.
      *>   POS - 15.94.4 r1 b.1's own worked example: "0 1" reports position 3.
      *>   NEG1 - "-1,234.56" under the parens convention: position 1.
      *>   MISSING - a DECLARED locale no environment provides raises EC-LOCALE-MISSING AT USE (8.2.1;
      *>   checking on - the declarative observes it and the COMPUTE is interrupted).
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6NV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(7)V99.
       01 T PIC 9(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE R = FUNCTION NUMVAL-C("1,234.56" LOCALE)
           IF R = 1234.56 DISPLAY "CUR OK" ELSE DISPLAY "CUR BAD " R END-IF
           COMPUTE R = FUNCTION NUMVAL-C("(1,234.56)" LOCALE)
           IF R = -1234.56 DISPLAY "PARENS OK" ELSE DISPLAY "PARENS BAD " R END-IF
           COMPUTE R = FUNCTION NUMVAL-C("USD 1,234.56" LOCALE US)
           IF R = 1234.56 DISPLAY "INTCURR OK" ELSE DISPLAY "INTCURR BAD " R END-IF
           COMPUTE R = FUNCTION NUMVAL-C("usd1,234.56" LOCALE US ANYCASE)
           IF R = 1234.56 DISPLAY "ANYCASE OK" ELSE DISPLAY "ANYCASE BAD " R END-IF
           MOVE FUNCTION TEST-NUMVAL-C("0 1" LOCALE) TO T
           IF T = 3 DISPLAY "POS OK" ELSE DISPLAY "POS BAD " T END-IF
           MOVE FUNCTION TEST-NUMVAL-C("-1,234.56" LOCALE) TO T
           IF T = 1 DISPLAY "NEG1 OK" ELSE DISPLAY "NEG1 BAD " T END-IF
           MOVE FUNCTION TEST-NUMVAL-C("usd1,234.56" LOCALE US) TO T
           IF T = 1 DISPLAY "CASE OK" ELSE DISPLAY "CASE BAD " T END-IF
           COMPUTE R = FUNCTION NUMVAL-C("1.23" LOCALE XX)
           DISPLAY "MISSING DONE"
           GOBACK.
END PROGRAM PB64T6NV.
*>--- test
*> id: l1_numval_family_cap_discriminators
*> rules: [AR-15.68.3-6, AR-15.69.3-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.68.3 AR6 (NUMVAL-C) and §2023:15.69.3 AR2 (NUMVAL-F) — "If native arithmetic is in
      *> effect, the total number of digits in argument-1 [NUMVAL-F: in the significand] shall not
      *> exceed 31." Native arithmetic is in effect here: there is no OPTIONS paragraph, and §2023:11.9.5.2
      *> GR4 says "If the ARITHMETIC clause is not specified in this source element or a containing
      *> source element, it is as if the ARITHMETIC clause were specified with the NATIVE phrase."
      *>
      *> ⛔ WHY THIS EXISTS BESIDE pb33_numval_family_digit_cap. pb33 pins the REJECT side for all three
      *> family members, and it carries a 31-digit control — but that control is FUNCTION NUMVAL(S31),
      *> on NUMVAL alone. For NUMVAL-C and NUMVAL-F pb33 is ONE-SIDED: it holds no NUMVAL-C and no
      *> NUMVAL-F reference that returns a value, so an implementation answering the §2023:15.3 implementor
      *> default 0 for EVERY NUMVAL-C and NUMVAL-F argument would satisfy every line pb33 asserts. A cap
      *> is a BOUNDARY, and a boundary is measured only by a matched pair astride it, on the function
      *> whose rule is being measured — never by its sibling's control.
      *>
      *> NVC-31 / NVC-34 — the NUMVAL-C pair. What rule 6 bounds is the DIGIT count, and the currency
      *>     string is not a digit: §2023:15.68.4 RV2, "The currency string, if any, and any grouping
      *>     separators preceding the decimal separator are ignored." So "$" + 25 + 6 digits is a
      *>     31-digit argument-1, at the bound and therefore REQUIRED to be accepted, and its value is
      *>     what comes back; "$" + 25 + 9 digits is 34, over the native cap, and §2023:15.3's closing
      *>     sentence supplies the implementor default ("If the EC-ARGUMENT-FUNCTION exception condition
      *>     is set to exist and checking for EC-ARGUMENT-FUNCTION is not enabled, the implementor
      *>     defines the result of the function reference" — 0, documented in CONFORMANCE.md).
      *>
      *> NVF-SIG31 / NVF-SIG34 — the NUMVAL-F pair, and NVF-SIG31 is the only case in the corpus that
      *>     discriminates the WORD rule 2 uses. Rule 2 bounds the SIGNIFICAND, not the argument:
      *>     "123456789012345678901234.5678901E+1" carries 31 significand digits — exactly at the bound,
      *>     so the rule requires it accepted — inside a string holding 32 digits. An implementation
      *>     that counted the whole argument would reject it and print the §2023:15.3 default instead of the
      *>     value. pb33's F34 cannot separate the two readings: 34 significand digits inside a 36-digit
      *>     string is over BOTH caps and yields the same observable either way.
      *>     The value is the same number NUMVAL reaches from a 31-digit argument carrying no exponent
      *>     (pb33's NUMVAL-31 line), so the two goldens print the same 31 characters by two routes.
      *>
      *> Checking is DISABLED here (no >>TURN), which is what makes 0 the observable for the reject half
      *> rather than a fatal termination — the same convention pb33 runs under.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1NVCAPDISC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> 31 digits behind a currency string - AT the native cap, legal.
       01 C31 PIC X(44) VALUE "$1234567890123456789012345.678901".
      *> 34 digits - over the native cap.
       01 C34 PIC X(44) VALUE "$1234567890123456789012345.678901234".
      *> 31 SIGNIFICAND digits inside a 32-digit string - legal, and the discriminator.
       01 F31 PIC X(44) VALUE "123456789012345678901234.5678901E+1".
      *> 34 significand digits - over the cap on the significand alone.
       01 F34 PIC X(44) VALUE "1234567890123456789012345678901234E+2".
       01 R   PIC S9(25)V9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION NUMVAL-C(C31)
           DISPLAY "NVC-31=" R
           COMPUTE R = FUNCTION NUMVAL-C(C34)
           DISPLAY "NVC-34=" R
           MOVE FUNCTION NUMVAL-F(F31) TO R
           DISPLAY "NVF-SIG31=" R
           MOVE FUNCTION NUMVAL-F(F34) TO R
           DISPLAY "NVF-SIG34=" R
           GOBACK.
       END PROGRAM L1NVCAPDISC.
*>--- test
*> id: pb4359_numval_c_anycase_2002
*> rules: [FMT-15.68.2, FMT-15.94.2, AR-15.68.3-4, AR-15.94.3-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> ANYCASE, THE KEYWORD OF FUNCTION NUMVAL-C / TEST-NUMVAL-C, IS A 2002 INTRODUCTION (kb/Work PB4359).
      *> 15.68.2 prints  FUNCTION NUMVAL-C ( argument-1 { LOCALE [ locale-name-1 ] / argument-2 } [ ANYCASE ] )  and
      *> 15.94.2 the same for TEST-NUMVAL-C; ISO/IEC 1989:2002 (15.55 / 15.76) printed [ ANYCASE ] already, and
      *> ANYCASE is a reserved word from 2002 (8.9) - below 2002 it is an ordinary user-defined word. This test is the
      *> introducing edition's witness; its refusal below 2002 is pb4359-numval-c-anycase-below-2002.
      *> The non-LOCALE form (the one that is NOT also a locale feature): 15.68.3 r4 f folds BOTH argument-1 and the
      *> currency string to lowercase before the currency string is matched.
      *>   ANYSTR - NUMVAL-C("usd 1,234.56" "USD" ANYCASE): argument-2 "USD" matches the written "usd" after the
      *>            fold, so the value is 1234.56 (15.68.4 r1, r2: the currency string and the grouping separator
      *>            are ignored).
      *>   ANYDEF - NUMVAL-C("$1,234.56" ANYCASE): neither argument-2 nor LOCALE, so 15.68.3 r3 supplies the
      *>            one currency string of the unit, the default sign '$'; a sign has no case, so the fold changes
      *>            nothing: 1234.56.
      *>   TANY   - TEST-NUMVAL-C("usd 1,234.56" "USD" ANYCASE): the argument conforms, so 15.94.4 r1 a is 0.
      *>   TPLAIN - the same call WITHOUT ANYCASE: the match is character for character (15.68.3 r4 a), the 'u' at
      *>            position 1 matches no currency string, and 15.94.4 r1 b returns the position of the first
      *>            character in error: 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4359ANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(7)V99.
       01 T PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION NUMVAL-C("usd 1,234.56" "USD" ANYCASE)
           IF R = 1234.56 DISPLAY "ANYSTR OK" ELSE DISPLAY "ANYSTR BAD " R END-IF
           COMPUTE R = FUNCTION NUMVAL-C("$1,234.56" ANYCASE)
           IF R = 1234.56 DISPLAY "ANYDEF OK" ELSE DISPLAY "ANYDEF BAD " R END-IF
           MOVE FUNCTION TEST-NUMVAL-C("usd 1,234.56" "USD" ANYCASE) TO T
           IF T = 0 DISPLAY "TANY OK" ELSE DISPLAY "TANY BAD " T END-IF
           MOVE FUNCTION TEST-NUMVAL-C("usd 1,234.56" "USD") TO T
           IF T = 1 DISPLAY "TPLAIN OK" ELSE DISPLAY "TPLAIN BAD " T END-IF
           GOBACK.
END PROGRAM PB4359ANY.
