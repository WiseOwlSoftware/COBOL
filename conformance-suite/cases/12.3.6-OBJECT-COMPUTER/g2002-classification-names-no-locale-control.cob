      *>--- conformance-case
      *> id: g2002-classification-names-no-locale-control
      *> rules: [SR-12.3.6.3-3, 2014-SR-12.3.5.2-3, 2002-SR-12.2.5.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of g2002-classification-names-no-locale:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19LOC2BK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION FOR ALPHANUMERIC IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS SUITE-LOCALE.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
