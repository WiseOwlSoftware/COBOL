      *>--- conformance-case
      *> id: user_default_locale_at_the_start_time
      *> rules: [2002-GR-14.5.6-1, 2014-GR-14.6.6-1, GR-14.6.6-1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> default-locales: {user: SUITE-OTHER-LC-TIME, system:
      *>    SUITE-LOCALE}
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR1 (§2002:14.5.6 GR1, §2014:14.6.6 GR1): "At run
      *> unit activation, the user default locale becomes the current
      *> locale for the run unit for all locale categories." This is the
      *> category LC_TIME.
      *> The run has two default locales: U is the user default and S the
      *> system default, and the harness promises that the two differ in
      *> this category. LOCALE-DATE writes the date with the locale it
      *> names, and without a name with the current one.
      *> No SET LOCALE is executed before the first text. After SET
      *> LOCALE LC_ALL TO USER-DEFAULT the text is the same one.
      *> Fails if the run unit begins with the system default locale, or
      *> with a locale of the compiler's own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CLTI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE U IS SUITE-OTHER-LC-TIME
           LOCALE S IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-U PIC X(40).
       01  T-S PIC X(40).
       01  T-C PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AT THE START"
           PERFORM SHOW-CURRENT
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "AFTER SET TO USER-DEFAULT"
           PERFORM SHOW-CURRENT
           STOP RUN.
       SHOW-CURRENT.
           MOVE FUNCTION LOCALE-DATE ("20021231" U) TO T-U
           MOVE FUNCTION LOCALE-DATE ("20021231" S) TO T-S
           MOVE FUNCTION LOCALE-DATE ("20021231") TO T-C
           EVALUATE TRUE
               WHEN T-U = T-S DISPLAY "THE LOCALES AGREE"
               WHEN T-C = T-U DISPLAY "THE USER DEFAULT LOCALE"
               WHEN T-C = T-S DISPLAY "THE SYSTEM DEFAULT LOCALE"
               WHEN OTHER DISPLAY "ANOTHER LOCALE"
           END-EVALUATE.
