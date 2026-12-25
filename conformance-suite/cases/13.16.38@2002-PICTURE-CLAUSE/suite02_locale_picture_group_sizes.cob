      *>--- conformance-case
      *> id: suite02_locale_picture_group_sizes
      *> rules: [2002-GR-13.16.38.4-12, 2014-GR-13.18.40.4-12,
      *>    GR-13.18.40.5-12]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR12 (§2014:13.18.40.4 GR12, §2023:13.18.40.5
      *> GR12): "The decimal separator, the grouping separator, and the
      *> number of digits in a group are determined from the locale
      *> category LC_MONETARY."
      *> The locale of L has a grouping separator and does not put it
      *> after the 1 of 1234567.89, for its groups are not all of
      *> three digits (the harness promises it). So the character
      *> after the first digit is a digit, and a character that is no
      *> digit stands before the 7. NUMVAL-C with the locale reads
      *> the text by the same category and gives the amount back.
      *> A compiler that always makes groups of three digits writes
      *> its separator after the 1; one that groups nothing has no
      *> separator before the 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02LGS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-OTHER-LC-MONETARY-GROUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC 9(7).99 LOCALE IS L SIZE IS 40 USAGE NATIONAL.
       01  X PIC N(40).
       01  V PIC 9(7)V99.
       01  P PIC 99.
       01  Q PIC 99.
       01  S PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234567.89 TO E.
           MOVE E TO X.
           PERFORM VARYING P FROM 1 BY 1
               UNTIL P > 38 OR X (P:1) = N"1"
               CONTINUE
           END-PERFORM.
           ADD 1 TO P.
           IF X (P:1) = N"2"
               DISPLAY "NO SEPARATOR AFTER THE FIRST DIGIT"
           ELSE
               DISPLAY "THE FIRST GROUP IS ONE DIGIT"
           END-IF.
           PERFORM VARYING Q FROM P BY 1
               UNTIL Q > 39 OR X (Q:1) = N"7"
               IF X (Q:1) IS NOT NUMERIC
                   ADD 1 TO S
               END-IF
           END-PERFORM.
           IF S > 0
               DISPLAY "THE DIGITS ARE GROUPED"
           ELSE
               DISPLAY "THE DIGITS ARE NOT GROUPED"
           END-IF.
           MOVE FUNCTION NUMVAL-C (X LOCALE L) TO V.
           IF V = 1234567.89
               DISPLAY "READ BACK"
           ELSE
               DISPLAY "READ BACK ANOTHER AMOUNT"
           END-IF.
           STOP RUN.
