      *>--- conformance-case
      *> id: table11_plus_cs_refused
      *> rules: [SR-13.18.40.6-T11.4, 2002-SR-13.16.38.5-T12.4,
      *>    2014-SR-13.18.40.5-T12.4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table11_4_accepted_neighbour
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.18.40.6 (SR-13.18.40.6-T11.4): "+ |
      *> | | | |"
      *> The one violation is the picture $+9, a blank cell of Table 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T11NO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 A PIC $+9 LOCALE IS US SIZE IS 10.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
