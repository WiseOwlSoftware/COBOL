      *>--- conformance-case
      *> id: c13r-picture-locale-constant-self-flagged
      *> rules: [2014-SR-13.18.40.2-29, SR-13.18.40.3-32]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13r-picture-locale-constant-legal
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR32 "A format 2 PICTURE clause shall not be
      *> specified in a data item described with the CONSTANT RECORD
      *> clause, or in any data item subordinate to a data item described
      *> with the CONSTANT RECORD clause."
      *> K2 is described with the CONSTANT RECORD clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RCRSF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC Z9 LOCALE IS L SIZE IS 4.
       01  K1 CONSTANT RECORD.
           05 K1A PIC Z9.
<<     01  K2 CONSTANT RECORD PIC Z9 LOCALE IS L SIZE IS 4.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
