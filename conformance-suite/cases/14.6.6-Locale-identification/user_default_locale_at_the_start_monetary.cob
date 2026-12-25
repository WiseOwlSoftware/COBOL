      *>--- conformance-case
      *> id: user_default_locale_at_the_start_monetary
      *> rules: [2002-GR-14.5.6-1, 2014-GR-14.6.6-1, GR-14.6.6-1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> default-locales: {user: SUITE-OTHER-LC-MONETARY, system:
      *>    SUITE-LOCALE}
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR1 (§2002:14.5.6 GR1, §2014:14.6.6 GR1): "At run
      *> unit activation, the user default locale becomes the current
      *> locale for the run unit for all locale categories." This is the
      *> category LC_MONETARY.
      *> The run has two default locales: U is the user default and S the
      *> system default, and the harness promises that the two differ in
      *> this category. An item whose LOCALE phrase names no locale is
      *> edited with the current one.
      *> No SET LOCALE is executed before the first text. After SET
      *> LOCALE LC_ALL TO USER-DEFAULT the text is the same one.
      *> Fails if the run unit begins with the system default locale, or
      *> with a locale of the compiler's own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CLMO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE U IS SUITE-OTHER-LC-MONETARY
           LOCALE S IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E-U PIC $Z9 LOCALE IS U SIZE IS 20 USAGE NATIONAL.
       01  E-S PIC $Z9 LOCALE IS S SIZE IS 20 USAGE NATIONAL.
       01  E-C PIC $Z9 LOCALE SIZE IS 20 USAGE NATIONAL.
       01  T-U PIC N(20).
       01  T-S PIC N(20).
       01  T-C PIC N(20).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AT THE START"
           PERFORM SHOW-CURRENT
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY "AFTER SET TO USER-DEFAULT"
           PERFORM SHOW-CURRENT
           STOP RUN.
       SHOW-CURRENT.
           MOVE 12 TO E-U E-S E-C
           MOVE E-U TO T-U
           MOVE E-S TO T-S
           MOVE E-C TO T-C
           EVALUATE TRUE
               WHEN T-U = T-S DISPLAY "THE LOCALES AGREE"
               WHEN T-C = T-U DISPLAY "THE USER DEFAULT LOCALE"
               WHEN T-C = T-S DISPLAY "THE SYSTEM DEFAULT LOCALE"
               WHEN OTHER DISPLAY "ANOTHER LOCALE"
           END-EVALUATE.
