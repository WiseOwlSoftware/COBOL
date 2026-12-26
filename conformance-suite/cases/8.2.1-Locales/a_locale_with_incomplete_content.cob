      *>--- conformance-case
      *> id: a_locale_with_incomplete_content
      *> rules: [2002-GR-8.2-p11, 2014-GR-8.2-p11, GR-8.2.1-p11]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.2.1 (§2014:8.2, §2002:8.2): "If the locale content is
      *> invalid or incomplete during an operation using a locale, the
      *> EC-LOCALE-INVALID exception condition is set to exist and the
      *> operation is unsuccessful."
      *> LX is a locale that is available and whose content for dates
      *> and times is not complete. LOCALE-DATE and LOCALE-TIME set the
      *> condition with it; with L1, a complete locale, they do not.
      *> Fails if default content stands in for the content that is not
      *> there and no condition is set, or if another condition is set.
      *> The condition is fatal, so "processing of the statement is
      *> interrupted" (§2023:14.6.13.1.3): the MOVE statement stores
      *> nothing, and X is KEPT after it. Fails if the condition is
      *> set and the default content is stored too.
       >>TURN EC-LOCALE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCINCOM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE LX IS SUITE-LOCALE-INCOMPLETE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(40).
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE.
       NO-CONTENT-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "COMPLETE"
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO X
           MOVE FUNCTION LOCALE-TIME("134507" L1) TO X
           DISPLAY "LOCALE-DATE"
           MOVE "KEPT" TO X
           MOVE FUNCTION LOCALE-DATE("20021231" LX) TO X
           DISPLAY X
           DISPLAY "LOCALE-TIME"
           MOVE "KEPT" TO X
           MOVE FUNCTION LOCALE-TIME("134507" LX) TO X
           DISPLAY X
           DISPLAY "END"
           STOP RUN.
