*>--- conformance-case
*> id: RV-15_6-T21_62-locale
*> rules: [RV-15.6-T21.62, RV-15.6-T21.88]
*> accept: {from: 2023}
*> requires: [A.4.9, A.4.12]
*> source-format: free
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
       PROGRAM-ID. PB64T6NV-N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(7)V99.
       01 T PIC 9(2).
       01  R-E PIC +9999999.99.
       01  T-E PIC Z9.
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
           IF R = 1234.56 DISPLAY "CUR OK" ELSE
           MOVE R TO R-E
           DISPLAY "CUR BAD " R-E END-IF
           COMPUTE R = FUNCTION NUMVAL-C("(1,234.56)" LOCALE)
           IF R = -1234.56 DISPLAY "PARENS OK" ELSE
           MOVE R TO R-E
           DISPLAY "PARENS BAD " R-E END-IF
           COMPUTE R = FUNCTION NUMVAL-C("USD 1,234.56" LOCALE US)
           IF R = 1234.56 DISPLAY "INTCURR OK" ELSE
           MOVE R TO R-E
           DISPLAY "INTCURR BAD " R-E END-IF
           COMPUTE R = FUNCTION NUMVAL-C("usd1,234.56" LOCALE US ANYCASE)
           IF R = 1234.56 DISPLAY "ANYCASE OK" ELSE
           MOVE R TO R-E
           DISPLAY "ANYCASE BAD " R-E END-IF
           MOVE FUNCTION TEST-NUMVAL-C("0 1" LOCALE) TO T
           IF T = 3 DISPLAY "POS OK" ELSE
           MOVE T TO T-E
           DISPLAY "POS BAD " T-E END-IF
           MOVE FUNCTION TEST-NUMVAL-C("-1,234.56" LOCALE) TO T
           IF T = 1 DISPLAY "NEG1 OK" ELSE
           MOVE T TO T-E
           DISPLAY "NEG1 BAD " T-E END-IF
           MOVE FUNCTION TEST-NUMVAL-C("usd1,234.56" LOCALE US) TO T
           IF T = 1 DISPLAY "CASE OK" ELSE
           MOVE T TO T-E
           DISPLAY "CASE BAD " T-E END-IF
           COMPUTE R = FUNCTION NUMVAL-C("1.23" LOCALE XX)
           DISPLAY "MISSING DONE"
           STOP RUN.
