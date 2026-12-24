      *>--- conformance-case
      *> id: alphabet_of_the_current_locale
      *> rules: [FMT-12.3.7.2, 2014-FMT-12.3.6.1]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The locale-name of the ALPHABET clause's LOCALE phrase is in
      *> brackets, so ALPHABET ... IS LOCALE alone is legal
      *> (§2014:12.3.6.1). The control of
      *> pb64t1-alphabet-locale-name-undeclared, which adds a name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1AUND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET SWE IS LOCALE.
       PROCEDURE DIVISION.
           DISPLAY "CONTROL"
           STOP RUN.
