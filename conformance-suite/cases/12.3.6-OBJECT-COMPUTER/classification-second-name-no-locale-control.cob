      *>--- conformance-case
      *> id: classification-second-name-no-locale-control
      *> rules: [SR-12.3.6.3-3, 2014-SR-12.3.5.2-3, 2002-SR-12.2.5.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of classification-second-name-no-locale: both
      *> names are defined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108LB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOCA LOCB.
       SPECIAL-NAMES.
           LOCALE LOCA IS SUITE-LOCALE
           LOCALE LOCB IS SUITE-LOCALE-2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
