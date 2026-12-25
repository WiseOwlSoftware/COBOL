      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-3-control
      *> rules: [2014-SR-12.3.5.2-3, 2002-SR-12.2.5.2-3, SR-12.3.6.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_5_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19LOC2K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION FOR NATIONAL IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS SUITE-LOCALE.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
