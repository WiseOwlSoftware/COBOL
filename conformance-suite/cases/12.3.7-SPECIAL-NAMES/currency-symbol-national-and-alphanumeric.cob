      *>--- conformance-case
      *> id: currency-symbol-national-and-alphanumeric
      *> rules: [SR-12.3.7.3-20, 2014-SR-12.3.6.2-20,
      *>    SR-12.3.7.3-21, 2014-SR-12.3.6.2-21]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: currency-symbol-national-and-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR21 (§2014:12.3.6.2 SR21): "No two
      *> CURRENCY SIGN clauses within a single source unit shall
      *> specify equivalent currency symbols unless they specify
      *> identical currency strings." The NOTE of SR20: "N'M',
      *> N'm', 'M', and 'm' used as currency symbols are all
      *> equivalent." The symbols are "U" and N"u", and the two
      *> strings differ. Fails if a symbol is known by the class of
      *> its literal and its character. The control has N"W".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109A01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
<<         CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL N"u".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
