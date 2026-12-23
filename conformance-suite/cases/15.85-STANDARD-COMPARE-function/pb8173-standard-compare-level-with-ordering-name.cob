      *>--- conformance-case
      *> id: pb8173-standard-compare-level-with-ordering-name
      *> rules: [AR-15.85.3-6, 2002-AR-15.69.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8173 - "FUNCTION STANDARD-COMPARE ( argument-1
      *> argument-2 [ ordering-name-1 ] [ argument-4 ] )": the level is
      *> argument-4 whether or not ordering-name-1 is written, and it
      *> "shall be a positive nonzero integer" (§2002:15.69.2 AR5,
      *> §2014:15.79.2 AR6, §2023:15.85.3 AR6). V has a digit after the
      *> decimal point, so it is no integer item, and the refusal names
      *> argument-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8173.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE ORD-T IS "ISO 14651_2020_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V      PIC 9V9 VALUE 2.0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY FUNCTION STANDARD-COMPARE
               ("a" "A" ORD-T V).
           STOP RUN.
