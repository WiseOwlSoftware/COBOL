      *>--- conformance-case
      *> id: pb7726-property-in-constant-record
      *> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A PROPERTY clause in a constant record writes the NO SET
      *> phrase (§2014:13.18.42.2 SR5, §2023:13.18.42.3 SR5). (kb/Work
      *> PB7726)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7726CD.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 W PIC X PROPERTY VALUE "A".
       END FACTORY.
       END CLASS PB7726CD.
