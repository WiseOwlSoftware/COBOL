      *>--- conformance-case
      *> id: locale_picture_has_the_locale_signs
      *> rules: [GR-13.18.40.4-18, GR-13.18.40.5-9, GR-13.18.40.5-12,
      *>    2002-GR-13.16.38.3-17, 2002-GR-13.16.38.4-9,
      *>    2002-GR-13.16.38.4-12, 2014-GR-13.18.40.3-17,
      *>    2014-GR-13.18.40.4-9, 2014-GR-13.18.40.4-12]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR18: the currency symbol of a format 2
      *> picture "indicates that the item is to include a currency
      *> string in accordance with the specifications in the locale".
      *> §2023:13.18.40.5 GR9 and GR12: that string and the grouping
      *> separator are those of LC_MONETARY.
      *> The program asks the locale itself. For each of five currency
      *> signs and five separators, TEST-NUMVAL-C with LOCALE, which
      *> reads the same category (§2023:15.94), says whether the sign
      *> with a 5, or the separator between groups of three digits, is
      *> one of the current locale. If it is, the edited item must have
      *> it: the currency sign once in 5 edited by $9, and in
      *> 1234567.89 edited by 9(7).99 the nine characters 1,234,567
      *> with that separator, so the groups have the size too. A
      *> locale that has none of the five signs is not asked anything.
      *> §2014:13.18.40.3 GR17 and 13.18.40.4 GR9 and GR12,
      *> §2002:13.16.38.3 GR17 and 13.16.38.4 GR9 and GR12 are the same.
      *> N is edited by 9, without the currency symbol, so none of the
      *> five signs that the locale has may stand in it: the symbol
      *> "indicates that the item is to include a currency string".
      *> Fails if N has a currency string,
      *> if the currency string or the separator of a locale that
      *> has one is left out, or is another than the locale's, or if
      *> the digits are grouped otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC $9 LOCALE SIZE 20 USAGE NATIONAL.
       01  N PIC 9 LOCALE SIZE 20 USAGE NATIONAL.
       01  G PIC 9(7).99 LOCALE SIZE 20 USAGE NATIONAL.
       01  X PIC N(20).
       01  K PIC 99.
       01  CURRENCY-FAULTS  PIC 9 VALUE 0.
       01  SEPARATOR-FAULTS PIC 9 VALUE 0.
       01  UNASKED-FAULTS   PIC 9 VALUE 0.
       01  T-C.
           05  C PIC N(1) OCCURS 5.
       01  T-S.
           05  S PIC N(1) OCCURS 5.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"$" TO C (1).
           MOVE N"¤" TO C (2).
           MOVE N"€" TO C (3).
           MOVE N"£" TO C (4).
           MOVE N"¥" TO C (5).
           MOVE N"," TO S (1).
           MOVE N"." TO S (2).
           MOVE N" " TO S (3).
           MOVE N"'" TO S (4).
           MOVE N"’" TO S (5).
           MOVE 5 TO B N.
           MOVE 1234567.89 TO G.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               PERFORM CURRENCY-P
               PERFORM SEPARATOR-P
           END-PERFORM.
           IF CURRENCY-FAULTS = 0
               DISPLAY "CURRENCY STRING OF THE LOCALE"
           ELSE
               DISPLAY "CURRENCY STRING LEFT OUT"
           END-IF.
           IF SEPARATOR-FAULTS = 0
               DISPLAY "GROUPING SEPARATOR OF THE LOCALE"
           ELSE
               DISPLAY "GROUPING SEPARATOR LEFT OUT"
           END-IF.
           IF UNASKED-FAULTS = 0
               DISPLAY "NO CURRENCY STRING WITHOUT THE SYMBOL"
           ELSE
               DISPLAY "CURRENCY STRING WITHOUT THE SYMBOL"
           END-IF.
           STOP RUN.
       CURRENCY-P.
           MOVE SPACES TO X.
           STRING C (I) N"5" DELIMITED BY SIZE INTO X.
           IF FUNCTION TEST-NUMVAL-C (X LOCALE) = 0
               MOVE 0 TO K
               INSPECT B TALLYING K FOR ALL C (I)
               IF K NOT = 1
                   ADD 1 TO CURRENCY-FAULTS
               END-IF
               MOVE 0 TO K
               INSPECT N TALLYING K FOR ALL C (I)
               IF K NOT = 0
                   ADD 1 TO UNASKED-FAULTS
               END-IF
           END-IF.
       SEPARATOR-P.
           MOVE SPACES TO X.
           STRING N"1" S (I) N"234" S (I) N"567"
               DELIMITED BY SIZE INTO X.
           IF FUNCTION TEST-NUMVAL-C (X LOCALE) = 0
               MOVE 0 TO K
               INSPECT G TALLYING K FOR ALL X (1:9)
               IF K NOT = 1
                   ADD 1 TO SEPARATOR-FAULTS
               END-IF
           END-IF.
