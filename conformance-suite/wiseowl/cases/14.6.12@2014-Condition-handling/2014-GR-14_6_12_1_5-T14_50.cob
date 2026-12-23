      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_50
      *> rules: [2014-GR-14.6.12.1.5-T14.50]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *> files: [zz-QQ.tailor]
      *> environment: {WISEOWL_COBOL_COLLATION_DIR: "."}
      *>---
      *> §2014:14.6.12.1.5 Table 14: EC-LOCALE-INVALID is fatal. The
      *> run directory is the collation directory, so zz-QQ is
      *> available and has no culture data for LC_TIME. The
      *> declarative completes normally, so AFTER is not reached.
       >>TURN EC-LOCALE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCINVF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE QQ IS "zz-QQ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INVALID.
       H0P.
           DISPLAY "H=" FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "BEFORE"
           MOVE FUNCTION LOCALE-DATE ("20140102" QQ) TO R
           DISPLAY "AFTER"
           STOP RUN.
