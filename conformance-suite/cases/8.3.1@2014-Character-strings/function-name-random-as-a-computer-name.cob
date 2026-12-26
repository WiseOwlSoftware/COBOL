      *>--- conformance-case
      *> id: function-name-random-as-a-computer-name
      *> rules: [2002-SR-8.3.1.1-5, 2014-SR-8.3.1.1-5, SR-8.3.2.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: computer_name_that_is_no_reserved_word
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.1 SR5 (§2002:8.3.1.1 SR5, §2023:8.3.2.1 SR5):
      *> "Intrinsic-function-names may be used as user-defined words
      *> and system-names, except for" the names LENGTH, RANDOM, SIGN
      *> and SUM. A computer-name is a system-name (§2014:8.3.1.1.2).
      *> Fails if the four names are refused as user-defined words
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDSYSF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. RANDOM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
