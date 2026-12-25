      *>--- conformance-case
      *> id: c13r-picture-locale-constant-legal
      *> rules: [2014-SR-13.18.40.2-29, SR-13.18.40.3-32]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the rule whose violations are the
      *> flagged tests c13r-picture-locale-constant-*: constant records
      *> without a format 2 PICTURE clause, beside a locale picture in an
      *> ordinary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RCRL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC Z9 LOCALE IS L SIZE IS 4.
       01  K1 CONSTANT RECORD.
           05 K1A PIC Z9.
       01  K2 CONSTANT RECORD PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
