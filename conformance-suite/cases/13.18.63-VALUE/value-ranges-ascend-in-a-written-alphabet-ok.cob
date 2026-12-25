      *>--- conformance-case
      *> id: value-ranges-ascend-in-a-written-alphabet-ok
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of value-range-of-equal-alphanumeric-literals and
      *> of value-range-of-equal-national-literals: in each range
      *> literal-2 is less than literal-3 in the alphabet of the IN
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VQC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC"
           ALPHABET AN FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC X VALUE "B".
           88  C1 VALUE "B" THRU "C" IN AA.
       01  V2 PIC N VALUE N"B".
           88  C2 VALUE N"B" THRU N"C" IN AN.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C1 DISPLAY "C1".
           IF C2 DISPLAY "C2".
           STOP RUN.
