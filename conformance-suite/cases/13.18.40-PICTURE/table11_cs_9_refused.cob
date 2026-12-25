      *>--- conformance-case
      *> id: table11_cs_9_refused
      *> rules: [SR-13.18.40.6-T11.2, 2002-SR-13.16.38.5-T12.2,
      *>    2014-SR-13.18.40.5-T12.2, SR-13.18.40.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table11_2_accepted_neighbour
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.18.40.6 (SR-13.18.40.6-T11.2): "cs |
      *> | | | X |"
      *> The one violation is the picture 9$9, a blank cell of Table 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T11NO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 A PIC 9$9 LOCALE IS US SIZE IS 10.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
