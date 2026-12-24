      *>--- conformance-case
      *> id: table11_period_period_refused
      *> rules: [SR-13.18.40.6-T11.3]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.18.40.6 (SR-13.18.40.6-T11.3): ". |
      *> X | X | | X | X"
      *> The one violation is a second decimal point, a blank cell of
      *> Table 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T11NO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.9.9 LOCALE IS US SIZE IS 10.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
