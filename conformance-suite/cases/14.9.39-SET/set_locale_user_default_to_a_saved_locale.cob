      *>--- conformance-case
      *> id: set_locale_user_default_to_a_saved_locale
      *> rules: [GR-14.9.39.4-22, 2014-GR-14.9.35.3-22,
      *>    2002-GR-14.8.35.3-19]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR22 (§2014:14.9.35.3 GR22, §2002:14.8.35.3
      *> GR19): "If USER-DEFAULT immediately follows the keyword LOCALE,
      *> the user default locale is set to the locale identified by the
      *> second operand." The second operand is identifier-10 here, a
      *> pointer to a saved locale.
      *> L2 writes a date in another way than L1. P gets the current
      *> locale while that is L2. Then the user default is L1 (first
      *> line), then it is the saved locale (second line), each made
      *> current for LC_TIME by TO USER-DEFAULT.
      *> Fails if the pointer is checked and the user default stays L1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOCUS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 D PIC X(40).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE("20021231" L2) TO D2
           SET LOCALE LC_ALL TO L2
           SET P TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO L1
           SET LOCALE USER-DEFAULT TO L1
           SET LOCALE LC_TIME TO USER-DEFAULT
           DISPLAY "FROM THE LOCALE-NAME"
           PERFORM SHOW
           SET LOCALE USER-DEFAULT TO P
           SET LOCALE LC_TIME TO USER-DEFAULT
           DISPLAY "FROM THE SAVED LOCALE"
           PERFORM SHOW
           STOP RUN.
       SHOW.
           MOVE FUNCTION LOCALE-DATE("20021231") TO D
           EVALUATE D
             WHEN D1 DISPLAY "  DATE OF L1"
             WHEN D2 DISPLAY "  DATE OF L2"
             WHEN OTHER DISPLAY "  ANOTHER DATE"
           END-EVALUATE.
