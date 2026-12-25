      *>--- conformance-case
      *> id: suite14_classification_of_a_named_locale
      *> rules: [GR-12.3.6.4-8, RV-15.57.4-3, RV-15.97.4-3,
      *>    2014-GR-12.3.5.3-8, 2014-RV-15.53.3-3, 2014-RV-15.90.3-3,
      *>    DOC-A.4.9-7, DOC-A.4.9-13, FMT-12.3.6.2, 2014-RV-15.90.3-2,
      *>    RV-15.97.4-2]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.5.3 GR8: "If locale-name-1 or locale-name-2 is
      *> specified, the associated character classification is defined
      *> by category LC_CTYPE in the locale identified by that
      *> locale-name." The current locale is L2; the CLASSIFICATION
      *> clause names L1, so the letters are mapped as with L1 as the
      *> argument of the function. The letters are the locale's and
      *> are not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLCLASS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS L1.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LETTERS PIC X(52) VALUE
           "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz".
       01 A PIC X(80).
       01 B PIC X(80).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L1) TO A
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L2) TO B
           IF A NOT = B DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           SET LOCALE LC_CTYPE TO L2
           MOVE FUNCTION UPPER-CASE(LETTERS) TO A
           MOVE FUNCTION UPPER-CASE(LETTERS LOCALE L1) TO B
           IF A = B DISPLAY "UPPER BY THE LOCALE NAMED"
           ELSE DISPLAY "UPPER BY ANOTHER LOCALE" END-IF
           MOVE FUNCTION LOWER-CASE(LETTERS) TO A
           MOVE FUNCTION LOWER-CASE(LETTERS LOCALE L1) TO B
           IF A = B DISPLAY "LOWER BY THE LOCALE NAMED"
           ELSE DISPLAY "LOWER BY ANOTHER LOCALE" END-IF
           STOP RUN.
