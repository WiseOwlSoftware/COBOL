      *>--- conformance-case
      *> id: content-entry-national-range-alphanumeric-alphabet
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content-entry-alphabet-of-its-class-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR31 (§2002:13.16.61.2 SR23, §2014:13.18.63.2
      *> SR26): "If literal-2 and literal-3 or literal-5 and literal-6
      *> are of class national, alphabet-name-1 shall reference an
      *> alphabet that defines a national collating sequence;
      *> otherwise, alphabet-name-1 shall reference an alphabet that
      *> defines an alphanumeric collating sequence."
      *> Literal-5 and literal-6 are national and AA is an alphanumeric
      *> alphabet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VM1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS "ABC"
           ALPHABET AN FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC N.
<<         88  VALUES N"A" THRU N"C" IN AA VALID.
       01  V2 PIC X.
           88  VALUES "A" THRU "C" IN AA VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
