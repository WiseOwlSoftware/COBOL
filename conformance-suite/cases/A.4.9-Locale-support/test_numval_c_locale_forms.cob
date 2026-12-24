      *>--- conformance-case
      *> id: test_numval_c_locale_forms
      *> rules: [DOC-A.4.9-12]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:A.4.9 item 12: the LOCALE keyword and locale-name-1 of
      *> the TEST-NUMVAL-C function are optional, and a compiler that
      *> claims them accepts both forms and returns the value of
      *> §2023:15.94.4 RV1.
      *> The format of an amount is the locale's own, so the arguments
      *> are the two that every locale judges alike:
      *>   one digit      an amount without currency string, sign,
      *>                  separator or fraction: RV1a, 0.
      *>   three spaces   "argument-1 contains only spaces" (NOTE):
      *>                  RV1c, FUNCTION LENGTH (argument-1) + 1, 4.
      *> Fails if a form is refused, if a valid argument is reported
      *> as an error (the digit), or if the arguments are not checked
      *> (0 for the spaces).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVCLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LX IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DIGIT-ARG       PIC X VALUE "5".
       01  SPACES-ARG      PIC XXX VALUE SPACES.
       01  R               PIC 99.
       01  R-E             PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE FUNCTION TEST-NUMVAL-C (DIGIT-ARG LOCALE) TO R
           MOVE R TO R-E
           DISPLAY "CURRENT LOCALE, DIGIT  " R-E
           MOVE FUNCTION TEST-NUMVAL-C (SPACES-ARG LOCALE) TO R
           MOVE R TO R-E
           DISPLAY "CURRENT LOCALE, SPACES " R-E
           MOVE FUNCTION TEST-NUMVAL-C (DIGIT-ARG LOCALE LX) TO R
           MOVE R TO R-E
           DISPLAY "LOCALE LX, DIGIT       " R-E
           MOVE FUNCTION TEST-NUMVAL-C (SPACES-ARG LOCALE LX) TO R
           MOVE R TO R-E
           DISPLAY "LOCALE LX, SPACES      " R-E
           STOP RUN.
