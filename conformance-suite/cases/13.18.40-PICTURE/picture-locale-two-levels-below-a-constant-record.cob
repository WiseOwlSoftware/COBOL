      *>--- conformance-case
      *> id: picture-locale-two-levels-below-a-constant-record
      *> rules: [SR-13.18.40.3-32, 2014-SR-13.18.40.2-29]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13r-picture-locale-constant-legal
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR32: "A format 2 PICTURE clause shall not be
      *> specified in a data item described with the CONSTANT RECORD
      *> clause, or in any data item subordinate to a data item
      *> described with the CONSTANT RECORD clause." K1A is subordinate
      *> to K1 through the group K1G. Fails if the immediate group of
      *> the item alone is asked for the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLC2L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1 PIC Z9 LOCALE IS L SIZE IS 4.
       01  K1 CONSTANT RECORD.
           05 K1G.
<<            10 K1A PIC Z9 LOCALE IS L SIZE IS 4.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
