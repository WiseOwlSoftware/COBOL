      *>--- conformance-case
      *> id: suite14_set_to_a_missing_locale
      *> rules: [GR-14.9.39.4-24, GR-8.2.1-p11, RV-15.51.4-3,
      *>    RV-15.52.4-1, RV-15.53.4-1, 2014-GR-14.9.35.3-24,
      *>    2014-GR-8.2-p11, 2014-RV-15.47.3-3,
      *>    2014-RV-15.48.3-1, 2014-RV-15.49.3-1,
      *>    2002-GR-14.8.35.3-21, 2002-RV-15.40.3-3, GR-8.3.2.7-p1,
      *>    2002-RV-15.41.3-1, GR-14.6.13.1.6-T13.68,
      *>    2014-GR-14.6.12.1.5-T14.52, 2002-GR-14.5.12.1.5-T14.42,
      *>    2002-GR-8.2-p11]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR24: "If the locale specified by
      *> locale-name-1 is not available, the EC-LOCALE-MISSING
      *> exception condition is set to exist." §2014:8.2: "the
      *> operation is unsuccessful", so L1 is still the current locale
      *> after the SET and the date is written as before. Each
      *> function with the missing locale sets the condition too. So
      *> does SET LOCALE USER-DEFAULT, which sets no category.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLMISS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE LX IS SUITE-LOCALE-MISSING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(40).
       01 B PIC X(40).
       01 X PIC X(40).
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-LOCALE SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       NO-LOCALE-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-DATE("20021231") TO A
           DISPLAY "SET"
           SET LOCALE LC_TIME TO LX
           MOVE FUNCTION LOCALE-DATE("20021231") TO B
           IF A = B DISPLAY "THE LOCALE IS UNCHANGED"
           ELSE DISPLAY "THE LOCALE CHANGED" END-IF
           DISPLAY "LOCALE-DATE"
           MOVE FUNCTION LOCALE-DATE("20021231" LX) TO X
           DISPLAY "LOCALE-TIME"
           MOVE FUNCTION LOCALE-TIME("134507" LX) TO X
           DISPLAY "LOCALE-COMPARE"
           MOVE FUNCTION LOCALE-COMPARE("A" "B" LX) TO X
           DISPLAY "USER-DEFAULT"
           SET LOCALE USER-DEFAULT TO LX
           STOP RUN.
