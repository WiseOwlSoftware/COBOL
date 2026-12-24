*>--- conformance-case
*> id: suite14_locale_missing
*> rules: [GR-12.3.7.4-5, GR-14.9.39.4-24, RV-15.51.4-3,
*>    GR-8.3.2.2.14-p1, 2014-GR-8.3.1.1.1.14-p1, 2014-GR-8.2-p11]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
      *> A locale-name whose external locale is not available sets
      *> EC-LOCALE-MISSING at the SET LOCALE statement and at
      *> LOCALE-COMPARE (§2014:8.2, §2023:14.9.39.4 GR24, §2023:15.51.4
      *> RV3). No implementation has a locale of the name written here.
      *> The receiver of the interrupted MOVE keeps "?".
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE BM IS "NOSUCHLOCALE-NOSUCHLOCALE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R               PIC X VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET LOCALE LC_COLLATE TO BM
           DISPLAY "SET=done"
           MOVE FUNCTION LOCALE-COMPARE("a" "b" BM) TO R
           DISPLAY "BM=" R
           STOP RUN.
