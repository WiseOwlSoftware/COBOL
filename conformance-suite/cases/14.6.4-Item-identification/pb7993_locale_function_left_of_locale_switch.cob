      *>--- conformance-case
      *> id: pb7993_locale_function_left_of_locale_switch
      *> rules: [GR-14.6.4-1, GR-14.6.4-7, 2014-GR-14.6.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.4 (§2002:14.5.4, §2014:14.6.4): locale
      *> identification is the first step of an identifier's item
      *> identification, and "the identifiers within a statement are
      *> evaluated in left to right order as the first operation of
      *> the execution of that statement".
      *> LOCALE-DATE reads the current locale of the category LC_TIME.
      *> P7993L sets that category to locale L1 and returns "!".
      *> DERIVATION. D1 and D2 are the date 2002-12-31 as L1 and L2
      *> write it; S1 holds both, by the locale-name as argument. In
      *> the STRING statement the reference to the left of P7993L is
      *> evaluated in L2, the one to its right in L1: it sends D2, "!"
      *> and D1. The dates are the locales' and are not shown.
      *> WHY IT CAN FAIL. A function that reads the current locale
      *> after the switch to its right gives D1 twice, another text:
      *> the harness promises two dates (kb/Work PB7993).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7993L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       M-P.
           SET LOCALE LC_TIME TO L1
           MOVE "!" TO R
           GOBACK.
       END FUNCTION P7993L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7993LOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L2 IS SUITE-OTHER-LC-TIME
           LOCALE L1 IS SUITE-LOCALE.
       REPOSITORY.
           FUNCTION P7993L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D2 PIC X(40).
       01 D1 PIC X(40).
       01 S1 PIC X(100).
       01 S2 PIC X(100).
       PROCEDURE DIVISION.
       M-P.
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D1
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D2
           MOVE SPACES TO S1 S2
           IF D1 NOT = D2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           STRING FUNCTION LOCALE-DATE ("20021231" L2) "!"
               FUNCTION LOCALE-DATE ("20021231" L1)
               DELIMITED BY SIZE INTO S1
           STRING FUNCTION LOCALE-DATE ("20021231")
               FUNCTION P7993L
               FUNCTION LOCALE-DATE ("20021231")
               DELIMITED BY SIZE INTO S2
           IF S1 = S2 DISPLAY "STRING OK"
             ELSE DISPLAY "STRING WRONG" END-IF
           STOP RUN.
       END PROGRAM P7993LOC.
