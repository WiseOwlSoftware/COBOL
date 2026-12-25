      *>--- conformance-case
      *> id: content-entry-range-of-equal-alphanumeric-literals
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content-entry-ranges-ascend-in-a-written-alphabet-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR38 b): "when literal-5 is of class
      *> alphanumeric or national, and the runtime collating sequence
      *> is known, the value of literal-5 shall be less than the value
      *> of literal-6." (§2002:13.16.61.2 SR28 and §2014:13.18.63.2
      *> SR31 say the same.) The alphabet of the IN phrase is written
      *> in the program, so the runtime collating sequence is known.
      *> The two alphanumeric literals are equal. A compiler that
      *> refuses a descending range of characters alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VP1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC"
           ALPHABET AN FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC X.
<<         88  VALUES "B" THRU "B" IN AA VALID.
       01  V2 PIC N.
           88  VALUES N"B" THRU N"C" IN AN VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
