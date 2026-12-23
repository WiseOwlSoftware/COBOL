      *>--- conformance-case
      *> id: 2014-GR-8_2-p11
      *> rules: [2014-GR-8.2-p11]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *> files: [zz-QQ.tailor]
      *> environment: {WISEOWL_COBOL_COLLATION_DIR: "."}
      *>---
      *> The run directory is the collation directory, so zz-QQ is available and has no culture data.
       >>TURN EC-LOCALE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCINV14.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE QQ IS "zz-QQ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R               PIC X(20) VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INVALID.
       H-P.
           DISPLAY "LOCALE INVALID"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE("20260819" QQ) TO R
           DISPLAY "R=" R
           STOP RUN.
