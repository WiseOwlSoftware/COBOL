      *>--- conformance-case
      *> id: standard_compare_by_the_named_table
      *> rules: [AR-15.85.3-5]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.3 AR5: "Ordering-name-1 identifies the ordering
      *> table to be used for the comparison." Without it "the default
      *> ordering table 'ISO 14651_2020_TABLE1' described in Annex A of
      *> ISO/IEC 14651:2020 shall be used", and that table puts a^b
      *> after a-b (pb7768_standard_compare_table_of_2023).
      *> SUITE-OTHER-ORDER-TABLE is a table that puts it before, so the
      *> two calls differ. Fails if the comparison is by the default
      *> table whatever table the ordering-name identifies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10STDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT IS SUITE-OTHER-ORDER-TABLE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NAMED TABLE "
               FUNCTION STANDARD-COMPARE("a^b" "a-b" OT).
           DISPLAY "DEFAULT TABLE "
               FUNCTION STANDARD-COMPARE("a^b" "a-b").
           STOP RUN.
