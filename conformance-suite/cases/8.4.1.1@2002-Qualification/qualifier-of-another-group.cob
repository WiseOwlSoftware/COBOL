      *>--- conformance-case
      *> id: qualifier-of-another-group
      *> rules: [1985-SR-IV.4.3.8.1-L2.4, 2002-SR-8.4.1.1.2-4,
      *>    2014-SR-8.4.1.1.2-4, SR-8.4.2.2.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: qualifier-of-another-group-control
      *>---
      *> §2002:8.4.1.1.2 SR4: "Each data-name-2 shall be the name
      *> associated with a level number to which the item being
      *> qualified is subordinate." FLD is not subordinate to GRP-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALOTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-1.
          05 FLD PIC X VALUE "A".
       01 GRP-2.
          05 OTH PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY FLD OF GRP-2.
           DISPLAY "OK".
           STOP RUN.
