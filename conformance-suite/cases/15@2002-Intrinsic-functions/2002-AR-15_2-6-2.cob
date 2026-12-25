      *>--- conformance-case
      *> id: 2002-AR-15_2-6-2
      *> rules: [2002-AR-15.2-6, 2002-RV-15.5-T22.50,
      *>    2002-RV-15.5-T22.71]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.2 6): "Keyword. A keyword shall be specified in
      *> accordance with the function definition." The keywords of
      *> the functions of 2002 are ANYCASE and LOCALE, of NUMVAL-C
      *> and TEST-NUMVAL-C (§2002:15.55.1, §2002:15.76.1). With
      *> ANYCASE "the matching rules for detecting a currency string
      *> in argument-1 are case-insensitive" (§2002:15.55.2 AR3): usd
      *> matches USD, and TEST-NUMVAL-C returns 0; without it the
      *> first character is in error, 1 (§2002:15.76.3 RV1). LOCALE
      *> is given with no locale-name, so the current locale is used
      *> and no name of the implementor's is needed. The argument has
      *> digits only, which conform in every locale (§2002:15.55.2
      *> AR6b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(4)V99.
       01 V-E PIC ZZZ9.99.
       01 T PIC 99.
       01 T-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE V ROUNDED =
               FUNCTION NUMVAL-C ("usd1,234.50" "USD" ANYCASE)
           MOVE V TO V-E
           DISPLAY "ANYCASE " V-E
           MOVE FUNCTION TEST-NUMVAL-C ("usd12.5" "USD" ANYCASE) TO T
           MOVE T TO T-E
           DISPLAY "TEST, ANYCASE " T-E
           MOVE FUNCTION TEST-NUMVAL-C ("usd12.5" "USD") TO T
           MOVE T TO T-E
           DISPLAY "TEST, NO ANYCASE " T-E
           COMPUTE V ROUNDED = FUNCTION NUMVAL-C ("1234" LOCALE)
           MOVE V TO V-E
           DISPLAY "LOCALE " V-E
           MOVE FUNCTION TEST-NUMVAL-C ("1234" LOCALE) TO T
           MOVE T TO T-E
           DISPLAY "TEST, LOCALE " T-E
           MOVE FUNCTION TEST-NUMVAL-C ("1234" LOCALE ANYCASE) TO T
           MOVE T TO T-E
           DISPLAY "TEST, BOTH " T-E
           STOP RUN.
