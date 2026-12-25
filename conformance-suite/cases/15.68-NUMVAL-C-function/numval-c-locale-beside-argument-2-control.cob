      *>--- conformance-case
      *> id: numval-c-locale-beside-argument-2-control
      *> rules: [FMT-15.68.2, 2014-FMT-15.63.1, 2002-FMT-15.55.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of numval-c-locale-beside-argument-2: argument-2
      *> alone is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28NVK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION NUMVAL-C ("USD5" "USD")
           IF R = 5 DISPLAY "FIVE" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
