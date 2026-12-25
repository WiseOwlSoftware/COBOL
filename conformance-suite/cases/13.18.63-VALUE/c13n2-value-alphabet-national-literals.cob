      *>--- conformance-case
      *> id: c13n2-value-alphabet-national-literals
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-value-alphabet-national-literals-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR31: "Alphabet-name-1 may be specified only when
      *> the literals specified in the THROUGH phrase are of class
      *> alphanumeric or national. If literal-2 and literal-3 or literal-5
      *> and literal-6 are of class national, alphabet-name-1 shall
      *> reference an alphabet that defines a national collating sequence;
      *> otherwise, alphabet-name-1 shall reference an alphabet that
      *> defines an alphanumeric collating sequence." (§2002:13.16.61.2
      *> SR23 and §2014:13.18.63.2 SR26 say the same.)
      *> This leg: national literals name an alphabet that defines an
      *> alphanumeric collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C229A5A1D7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N VALUE N"B".
<<        88 C VALUE N"A" THRU N"C" IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
