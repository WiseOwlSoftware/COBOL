      *>--- conformance-case
      *> id: suite23_locale_picture_every_pair
      *> rules: [GR-13.18.40.4-18, GR-13.18.40.5-9,
      *>    GR-13.18.40.5-12, SR-13.18.40.6-T11.1, SR-13.18.40.6-p10,
      *>    2002-GR-13.16.38.3-17, 2002-GR-13.16.38.4-9,
      *>    2014-GR-13.18.40.3-17, 2014-GR-13.18.40.4-9,
      *>    GR-13.18.40.5-15, SR-13.18.40.6-T11.3,
      *>    2014-SR-13.18.40.5-T12.3, 2002-SR-13.16.38.5-T12.3,
      *>    SR-13.18.40.6-T11.4, 2014-SR-13.18.40.5-T12.1,
      *>    2002-SR-13.16.38.5-T12.1, SR-13.18.40.6-T11.5,
      *>    2014-SR-13.18.40.5-T12.5, 2002-SR-13.16.38.5-T12.5,
      *>    2002-SR-13.16.38.2-28, 2014-SR-13.18.40.2-30,
      *>    SR-13.18.40.3-33, 2002-GR-13.16.38.4-14,
      *>    2014-GR-13.18.40.4-14, GR-13.18.40.5-14, 2002-GR-13.16.38.3-2,
      *>    2014-GR-13.18.40.3-2, GR-13.18.40.4-2,
      *>    2002-GR-13.16.38.3-1, 2014-GR-13.18.40.3-1, GR-13.18.40.4-1,
      *>    2002-SR-13.16.38.5-T12.4, 2014-SR-13.18.40.5-T12.4,
      *>    GR-13.18.40.4-17, 2014-GR-13.18.40.3-16,
      *>    2002-GR-13.16.38.3-16]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> O and R: "the data is aligned on the decimal point position with
      *> zero fill or truncation on either end" (§2023:13.18.40.5 GR14):
      *> 12.89 is 12 in 99, 1234 is 34.
      *> §2023:13.18.40.6 p10 and Table 11: a symbol may precede
      *> another in a format 2 picture where the table has an x. Every
      *> x is used: 9 after 9, cs, ., + and Z (A to E, row 1 of the
      *> table); cs after + (F); . after 9, cs, + and Z (C, G, H, I);
      *> Z after cs, ., + and Z (J, K, L, M).
      *> §2023:13.18.40.5 GR9 and GR12: the currency symbol, the
      *> decimal separator and the grouping separator are those of
      *> LC_MONETARY in the current locale, whatever they are there.
      *> NUMVAL-C and TEST-NUMVAL-C with LOCALE read the same category
      *> of the same locale, with the place it gives the currency
      *> string (p_cs_precedes, n_cs_precedes), so each edited form
      *> conforms (TEST-NUMVAL-C returns 0) and has the value moved.
      *> The values leave no zero to be suppressed. A locale may have
      *> no decimal separator and no negative sign, so the program
      *> makes the current locale one that has both.
      *> §2023:13.18.40.4 GR18: 9 is a digit position (N: 1234567.89,
      *> more digits than one group); . brings the decimal separator
      *> and the decimals, without it they are lost (O); + brings the
      *> sign, "If the symbol '+' is not specified, the item will be
      *> unsigned" (P); Z shows a leading zero as a space (Q). The
      *> symbol 9 "represents a digit position that shall contain a
      *> numeric character in the range 0 through 9" (T): 5 in 9(3).99
      *> is 005 and 00 with the zero fill of GR14, so the text has four
      *> zeros. No separator is a zero.
      *> §2014:13.18.40.3 GR17 and 13.18.40.4 GR9, §2002:13.16.38.3
      *> GR17 and 13.16.38.4 GR9 are the same rules, and Table 12 of
      *> both has the same x's.
      *> Q5 and R5: "When the usage of the subject of the entry is
      *> national, each symbol representing a character position defines
      *> a national character position" (§2023:13.18.40.4 GR1, under ALL
      *> FORMATS), and an alphanumeric one when it is display. Five
      *> positions have the bytes of five characters of N1, or of X1,
      *> however many bytes a national character has.
      *> Fails if a pair is refused, a separator or a sign is not the
      *> locale's, the currency string is at the wrong end, or a symbol
      *> has another meaning. A currency string
      *> or grouping separator that is left out is not caught, since a
      *> locale may have none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23LPIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LM IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 LOCALE SIZE 40 USAGE NATIONAL.
       01  B PIC $9 LOCALE SIZE 40 USAGE NATIONAL.
       01  C PIC 9.9 LOCALE SIZE 40 USAGE NATIONAL.
       01  D PIC +9 LOCALE SIZE 40 USAGE NATIONAL.
       01  E PIC Z9 LOCALE SIZE 40 USAGE NATIONAL.
       01  F PIC +$9 LOCALE SIZE 40 USAGE NATIONAL.
       01  G PIC $.99 LOCALE SIZE 40 USAGE NATIONAL.
       01  H PIC +.99 LOCALE SIZE 40 USAGE NATIONAL.
       01  I PIC Z.99 LOCALE SIZE 40 USAGE NATIONAL.
       01  J PIC $Z9 LOCALE SIZE 40 USAGE NATIONAL.
       01  K PIC .ZZ LOCALE SIZE 40 USAGE NATIONAL.
       01  L PIC +Z9 LOCALE SIZE 40 USAGE NATIONAL.
       01  M PIC ZZ9 LOCALE SIZE 40 USAGE NATIONAL.
       01  N PIC +$9(7).99 LOCALE SIZE 40 USAGE NATIONAL.
       01  O PIC 99 LOCALE SIZE 40 USAGE NATIONAL.
       01  P PIC 99 LOCALE SIZE 40 USAGE NATIONAL.
       01  Q PIC ZZ9 LOCALE SIZE 3 USAGE NATIONAL.
       01  R PIC 99 LOCALE SIZE 40 USAGE NATIONAL.
       01  T PIC 9(3).99 LOCALE SIZE 40 USAGE NATIONAL.
       01  Q5 PIC ZZ9 LOCALE SIZE 5 USAGE NATIONAL.
       01  R5 PIC ZZ9 LOCALE SIZE 5 USAGE DISPLAY.
       01  N1 PIC N.
       01  X1 PIC X.
       01  ZERO-COUNT PIC 9 VALUE 0.
       01  X PIC N(40).
       01  V PIC S9(7)V99.
       01  W PIC X.
       01  BAD-COUNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_MONETARY TO LM.
           MOVE 25 TO V.
           MOVE V TO A. MOVE A TO X. MOVE "A" TO W. PERFORM CHECK-P.
           MOVE V TO E. MOVE E TO X. MOVE "E" TO W. PERFORM CHECK-P.
           MOVE V TO J. MOVE J TO X. MOVE "J" TO W. PERFORM CHECK-P.
           MOVE -25 TO V.
           MOVE V TO L. MOVE L TO X. MOVE "L" TO W. PERFORM CHECK-P.
           MOVE 5 TO V.
           MOVE V TO B. MOVE B TO X. MOVE "B" TO W. PERFORM CHECK-P.
           MOVE V TO D. MOVE D TO X. MOVE "D" TO W. PERFORM CHECK-P.
           MOVE -5 TO V.
           MOVE V TO F. MOVE F TO X. MOVE "F" TO W. PERFORM CHECK-P.
           MOVE 5.2 TO V.
           MOVE V TO C. MOVE C TO X. MOVE "C" TO W. PERFORM CHECK-P.
           MOVE 5.25 TO V.
           MOVE V TO I. MOVE I TO X. MOVE "I" TO W. PERFORM CHECK-P.
           MOVE .25 TO V.
           MOVE V TO G. MOVE G TO X. MOVE "G" TO W. PERFORM CHECK-P.
           MOVE V TO K. MOVE K TO X. MOVE "K" TO W. PERFORM CHECK-P.
           MOVE -.25 TO V.
           MOVE V TO H. MOVE H TO X. MOVE "H" TO W. PERFORM CHECK-P.
           MOVE 125 TO V.
           MOVE V TO M. MOVE M TO X. MOVE "M" TO W. PERFORM CHECK-P.
           MOVE -1234567.89 TO V.
           MOVE V TO N. MOVE N TO X. MOVE "N" TO W. PERFORM CHECK-P.
           MOVE 12.89 TO O. MOVE O TO X. MOVE "O" TO W.
           MOVE 12 TO V.
           PERFORM CHECK-P.
           MOVE 1234 TO R. MOVE R TO X. MOVE "R" TO W.
           MOVE 34 TO V.
           PERFORM CHECK-P.
           MOVE 12 TO V.
           MOVE -12 TO P. MOVE P TO X. MOVE "P" TO W.
           PERFORM CHECK-P.
           IF BAD-COUNT = 0
               DISPLAY "SEVENTEEN PICTURES CONFORM"
           END-IF.
           MOVE 5 TO Q.
           IF Q (1:2) = N"  " AND Q (3:1) NOT = N" "
               DISPLAY "LEADING ZEROS ARE SPACES"
           ELSE
               DISPLAY "LEADING ZEROS WRONG"
           END-IF.
           MOVE 5 TO T.
           MOVE T TO X.
           INSPECT X TALLYING ZERO-COUNT FOR ALL N"0".
           IF ZERO-COUNT = 4
               DISPLAY "FOUR ZEROS FILLED"
           ELSE
               DISPLAY "ZEROS NOT FILLED"
           END-IF.
           IF FUNCTION BYTE-LENGTH (Q5)
                   = 5 * FUNCTION BYTE-LENGTH (N1)
               DISPLAY "FIVE NATIONAL POSITIONS"
           ELSE
               DISPLAY "NATIONAL POSITIONS WRONG"
           END-IF.
           IF FUNCTION BYTE-LENGTH (R5)
                   = 5 * FUNCTION BYTE-LENGTH (X1)
               DISPLAY "FIVE ALPHANUMERIC POSITIONS"
           ELSE
               DISPLAY "ALPHANUMERIC POSITIONS WRONG"
           END-IF.
           STOP RUN.
       CHECK-P.
           IF FUNCTION TEST-NUMVAL-C (X LOCALE) NOT = 0
               DISPLAY W " DOES NOT CONFORM"
               ADD 1 TO BAD-COUNT
           ELSE
               IF FUNCTION NUMVAL-C (X LOCALE) NOT = V
                   DISPLAY W " HAS ANOTHER VALUE"
                   ADD 1 TO BAD-COUNT
               END-IF
           END-IF.
