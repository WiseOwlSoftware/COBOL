      *>--- conformance-case
      *> id: anycase_with_national_arguments
      *> rules: [2002-AR-15.55.2-3, 2002-AR-15.76.2-4,
      *>    2014-AR-15.63.2-3, AR-15.68.3-4, RV-15.6-T21.62]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.55.2 AR3 (§2002:15.76.2 AR4 for TEST-NUMVAL-C): "If
      *> the ANYCASE keyword is specified, the matching rules for
      *> detecting a currency string in argument-1 are
      *> case-insensitive. If the ANYCASE keyword is not specified,
      *> the matching rules for detecting a currency string are case
      *> sensitive." The arguments are national.
      *> With ANYCASE N"usd5" and N"USD5" have the currency string,
      *> whichever of the two is in small letters. Without it
      *> N"usd5" is wrong from its first character on.
      *> Fails if a compiler folds the letters of alphanumeric
      *> arguments alone, or of one argument alone, or folds them
      *> always.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANYCNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION NUMVAL-C (N"usd5" N"USD" ANYCASE) TO E
           DISPLAY "SMALL LETTERS IN THE AMOUNT " E
           MOVE FUNCTION NUMVAL-C (N"USD6" N"usd" ANYCASE) TO E
           DISPLAY "SMALL LETTERS IN THE CURRENCY " E
           IF FUNCTION TEST-NUMVAL-C (N"usd5" N"USD" ANYCASE) = 0
               DISPLAY "ANYCASE MATCH"
           ELSE
               DISPLAY "ANYCASE NO MATCH"
           END-IF
           IF FUNCTION TEST-NUMVAL-C (N"USD5" N"usd" ANYCASE) = 0
               DISPLAY "ANYCASE MATCH"
           ELSE
               DISPLAY "ANYCASE NO MATCH"
           END-IF
           IF FUNCTION TEST-NUMVAL-C (N"usd5" N"USD") = 1
               DISPLAY "WRONG AT 1"
           ELSE
               DISPLAY "NOT WRONG AT 1"
           END-IF
           STOP RUN.
