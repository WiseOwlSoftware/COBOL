      *>--- conformance-case
      *> id: suite14_missing_locale_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.68, 2014-GR-14.6.12.1.5-T14.52,
      *>    2002-GR-14.5.12.1.5-T14.42]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9]
      *> source-format: fixed
      *>---
      *> The table of exception conditions gives EC-LOCALE-MISSING the
      *> category Fatal (§2014:14.6.12.1.5, table 14). SET LOCALE with
      *> a locale that is not available sets it to exist; the USE
      *> procedure shows its name and ends normally, and since the
      *> condition is fatal the run unit is then terminated: the line
      *> after the SET statement is not written.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLMISSF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-LOCALE-MISSING.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-LOCALE SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       NO-LOCALE-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "SET"
           SET LOCALE LC_TIME TO LX
           DISPLAY "AFTER"
           STOP RUN.
