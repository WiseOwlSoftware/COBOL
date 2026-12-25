      *>--- conformance-case
      *> id: c13n2-content-alphabet-numeric
      *> rules: [SR-13.18.63.3-36, SR-13.18.63.3-31,
      *>    2014-SR-13.18.63.2-26, 2002-SR-13.16.61.2-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-content-alphabet-numeric-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR36: "Syntax rules 10, 11, 13, 17, 26, 27, 28, 29,
      *> 30, and 31 above apply." (FORMAT 5)
      *> SR31: "Alphabet-name-1 may be specified only when the literals specified
      *> in the THROUGH phrase are of class alphanumeric or national."
      *> (§2002:13.16.61.2 SR23 and §2014:13.18.63.2 SR26 say the same.)
      *> This leg: an alphabet-name on a numeric range of a content-validation
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2CAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A7 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 N        PIC 99.
<<           88 VALUES 1 THRU 5 IN A7 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
