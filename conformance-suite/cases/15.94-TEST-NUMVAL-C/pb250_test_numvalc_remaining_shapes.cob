*>--- conformance-case
*> id: pb250_test_numvalc_remaining_shapes
*> rules: [2014-DOC-A.4.8-12, FMT-15.94.2, 2002-FMT-15.76.1, 2014-RV-15.6-T22.81,
*>    2014-AR-15.87.2-1, 2014-FMT-15.87.1, 2002-AR-15.76.2-3]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
      *> kb/Work PB250 - the three TEST-NUMVAL-C shapes the FMT-15.94.2 inventory row recorded as still
      *> owed. 15.94.2's general format is `FUNCTION TEST-NUMVAL-C ( argument-1 [ LOCALE [ locale-name-1 ]
      *> | argument-2 ] [ ANYCASE ] )` - a bracketed OPTIONAL stack of two ALTERNATIVES plus an orthogonal
      *> optional ANYCASE (5.2.6.2), so eight shapes are legal. Five were already covered by
      *> 2002/intrinsics_test_validators and 2002/pb64t6_numvalc_locale; these are the other three.
      *> 15.94.4 1)a): the returned value is 0 when argument-1 conforms to the NUMVAL-C argument rules.
      *> With LOCALE the format is that of category LC_MONETARY of the locale, which is the locale's own, so the
      *> two shapes with LOCALE read one digit, an amount in every locale: the currency string, the sign, the
      *> separators and the fraction digits are each permitted, none required (15.68.3 5) b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB250SHP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(2).
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
      *> SHAPE 2 of 8 - argument-1 ANYCASE, with NEITHER argument-2 nor LOCALE. 15.68.3 3) then supplies the
      *> one currency string of the compilation unit (no SPECIAL-NAMES CURRENCY clause here, so the default
      *> currency sign '$'), and 15.68.3 4) f)'s case fold is a no-op on a sign with no case: the argument
      *> conforms and 15.94.4 1)a) returns 0.
           MOVE FUNCTION TEST-NUMVAL-C("$1,234.56" ANYCASE) TO T
           IF T = 0 DISPLAY "A1CASE OK" ELSE
           MOVE T TO T-E
           DISPLAY "A1CASE BAD " T-E END-IF
      *> SHAPE 6 of 8 - argument-1 LOCALE ANYCASE, the bare LOCALE keyword with ANYCASE straight after it.
      *> The word following LOCALE is ANYCASE, so it is NOT consumed as locale-name-1 and the current locale
      *> applies. The digit 5 conforms in it: 0.
           MOVE FUNCTION TEST-NUMVAL-C("5" LOCALE ANYCASE) TO T
           IF T = 0 DISPLAY "LOCCASE OK" ELSE
           MOVE T TO T-E
           DISPLAY "LOCCASE BAD " T-E END-IF
      *> SHAPE 8 of 8 - argument-1 LOCALE locale-name-1 ANYCASE, all four elements: 0 again (the fold of a
      *> locale's own currency string is shown by pb64t6_numvalc_locale).
           MOVE FUNCTION TEST-NUMVAL-C("5" LOCALE LX ANYCASE) TO T
           IF T = 0 DISPLAY "LOCNAMECASE OK" ELSE
           MOVE T TO T-E
           DISPLAY "LOCNAMECASE BAD " T-E END-IF
           STOP RUN.
