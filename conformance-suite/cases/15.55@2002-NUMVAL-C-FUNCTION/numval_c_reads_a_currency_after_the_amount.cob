      *>--- conformance-case
      *> id: numval_c_reads_a_currency_after_the_amount
      *> rules: [2002-AR-15.55.2-6, 2014-AR-15.63.2-6, AR-15.68.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.55.2 AR6 (§2014:15.63.2 AR6, §2023:15.68.3 AR5): with
      *> LOCALE, "Argument-1 may contain a currency string that
      *> matches either locale field currency_symbol or the first
      *> three characters of locale field int_curr_symbol, in
      *> accordance with locale fields p_cs_precedes and
      *> n_cs_precedes."
      *> The locale is one that writes the currency string after the
      *> amount, positive or negative (the promise of the adapter).
      *> An item edited by the same category of that locale has a
      *> digit first and the currency string last, and NUMVAL-C
      *> gives its value back.
      *> Fails if the editing or the function takes the currency string
      *> only before the digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCAFTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-OTHER-LC-MONETARY-SIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC $ZZZZ9.99 LOCALE IS L SIZE IS 24 USAGE NATIONAL.
       01  S PIC +$ZZZZ9.99 LOCALE IS L SIZE IS 24 USAGE NATIONAL.
       01  X PIC N(24).
       01  I PIC 99.
       01  E PIC -(5)9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234.5 TO P
           MOVE P TO X
           PERFORM VARYING I FROM 1 BY 1
               UNTIL I = 24 OR X (I:1) NOT = N" "
               CONTINUE
           END-PERFORM
           IF X (I:1) IS NUMERIC
               DISPLAY "A DIGIT FIRST"
           ELSE
               DISPLAY "NO DIGIT FIRST"
           END-IF
           PERFORM VARYING I FROM 24 BY -1
               UNTIL I = 1 OR X (I:1) NOT = N" "
               CONTINUE
           END-PERFORM
           IF X (I:1) IS NUMERIC
               DISPLAY "A DIGIT LAST"
           ELSE
               DISPLAY "NO DIGIT LAST"
           END-IF
           MOVE FUNCTION NUMVAL-C (X LOCALE L) TO E
           DISPLAY E
           MOVE -1234.5 TO S
           MOVE S TO X
           MOVE FUNCTION NUMVAL-C (X LOCALE L) TO E
           DISPLAY E
           STOP RUN.
