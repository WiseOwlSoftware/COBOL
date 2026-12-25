      *>--- conformance-case
      *> id: alphabet-ordinal-above-the-native-set
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphabet-literals-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR14 b 1 (§2014:12.3.6.2 SR14 and
      *> §2002:12.2.6.2 SR14 the same): "Each numeric literal shall be
      *> an unsigned integer and shall have a value within the range of
      *> one through the maximum number of characters in the native
      *> alphanumeric character set."
      *> The ordinal is 9999999999, above the number of characters of
      *> any character set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AOA0.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AB IS 9999999999.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
