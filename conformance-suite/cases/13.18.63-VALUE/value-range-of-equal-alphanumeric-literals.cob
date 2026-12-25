      *>--- conformance-case
      *> id: value-range-of-equal-alphanumeric-literals
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-ranges-ascend-in-a-written-alphabet-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR26 b): "when literal-2 is of class
      *> alphanumeric or national, and the runtime collating sequence
      *> is known, the value of literal-2 shall be less than the value
      *> of literal-3." (§2002:13.16.61.2 SR18 and §2014:13.18.63.2
      *> SR21 say the same.) The alphabet of the IN phrase is written
      *> in the program, so the runtime collating sequence is known.
      *> The two alphanumeric literals are equal. A compiler that
      *> refuses a descending range of characters alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VQ1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC"
           ALPHABET AN FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC X VALUE "B".
<<         88  C1 VALUE "B" THRU "B" IN AA.
       01  V2 PIC N VALUE N"B".
           88  C2 VALUE N"B" THRU N"C" IN AN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
