      *>--- conformance-case
      *> id: content-entry-ranges-ascend-in-a-written-alphabet-ok
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of
      *> content-entry-range-of-equal-alphanumeric-literals and of
      *> content-entry-range-of-equal-national-literals: in each range
      *> literal-5 is less than literal-6 in the alphabet of the IN
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC"
           ALPHABET AN FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC X.
           88  VALUES "B" THRU "C" IN AA VALID.
       01  V2 PIC N.
           88  VALUES N"B" THRU N"C" IN AN VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
