      *>--- conformance-case
      *> id: locale_compare_uses_the_current_locale
      *> rules: [RV-15.51.4-3, 2014-RV-15.47.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.47.3 RV3: "otherwise, the current locale is used": the
      *> locale of LOCALE-COMPARE when no locale-name is specified, by
      *> its category LC_COLLATE (§2014:14.6.6 GR7).
      *> The relation conditions of this program use the same category
      *> of the same locale: its collating sequence is an alphabet
      *> IS LOCALE with no name, which is "the locale that is current
      *> at the time the collating sequence is used at runtime"
      *> (§2014:12.3.6.3 GR7). Both leave trailing spaces out
      *> (§2014:15.47.3 RV2; §2014:8.8.4.1.1.8.2 p1). So the two agree
      *> for each pair of values, whatever order the locale has: with
      *> the locale of the activation, and with the system default
      *> locale after a SET statement. 100 pairs are compared, letters
      *> of both cases, digits, a hyphen and a space among them.
      *> A function that uses the native order fails where the locale
      *> has another one. Where both defaults have the native order
      *> the test shows nothing. Not shown: a named locale, and
      *> EC-LOCALE-MISSING, which need a LOCALE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPCUR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS CUR-SEQ.
       SPECIAL-NAMES.
           ALPHABET CUR-SEQ IS LOCALE
           CLASS LESS-SIGN IS "<"
           CLASS EQUAL-SIGN IS "="
           CLASS GREATER-SIGN IS ">".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SAMPLE-T VALUE "aAbBzZ09 -".
           05  SAMPLE-C PIC X OCCURS 10 TIMES.
       01  I PIC 99.
       01  J PIC 99.
       01  R PIC X.
       01  OP-1 PIC X(3).
       01  OP-2 PIC X(3).
       01  VERDICT PIC X(9) VALUE "SAME".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM CHECK-ALL
           DISPLAY "AT ACTIVATION " VERDICT
           MOVE "SAME" TO VERDICT
           SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
           PERFORM CHECK-ALL
           DISPLAY "SYSTEM-DEFAULT " VERDICT
           STOP RUN.
       CHECK-ALL.
           PERFORM CHECK-ONE VARYING I FROM 1 BY 1 UNTIL I > 10
               AFTER J FROM 1 BY 1 UNTIL J > 10.
       CHECK-ONE.
           STRING "A" SAMPLE-C (I) "B" DELIMITED BY SIZE INTO OP-1
           STRING "A" SAMPLE-C (J) "A" DELIMITED BY SIZE INTO OP-2
           MOVE FUNCTION LOCALE-COMPARE (OP-1 OP-2) TO R
           EVALUATE TRUE
               WHEN OP-1 < OP-2
                   IF R NOT LESS-SIGN
                       MOVE "DIFFERENT" TO VERDICT
                   END-IF
               WHEN OP-1 > OP-2
                   IF R NOT GREATER-SIGN
                       MOVE "DIFFERENT" TO VERDICT
                   END-IF
               WHEN OTHER
                   IF R NOT EQUAL-SIGN
                       MOVE "DIFFERENT" TO VERDICT
                   END-IF
           END-EVALUATE.
