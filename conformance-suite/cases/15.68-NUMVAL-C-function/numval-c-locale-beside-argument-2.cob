      *>--- conformance-case
      *> id: numval-c-locale-beside-argument-2
      *> rules: [FMT-15.68.2, 2014-FMT-15.63.1, 2002-FMT-15.55.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: numval-c-locale-beside-argument-2-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.68.2 (§2014:15.63.1, §2002:15.55.1): LOCALE
      *> [locale-name-1] and argument-2 are the two alternatives of one
      *> pair of brackets, so one of them may be written and not both.
      *> The marked function-identifier has both. Fails if the operands
      *> after argument-1 are taken in a row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28NVB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = FUNCTION NUMVAL-C ("USD5" "USD" LOCALE L1)
           IF R = 5 DISPLAY "FIVE" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
