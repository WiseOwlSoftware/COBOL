      *>--- conformance-case
      *> id: g2023-repository-property-names-nothing
      *> rules: [SR-12.3.8.3-16]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: g2023-repository-property-names-nothing-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR16 - "there shall be information in the
      *> external repository for the property property-name-1 that is
      *> part of one of the classes or interfaces that are declared in
      *> this REPOSITORY paragraph": PRNONE, the one class of the
      *> paragraph, has the property AMOUNT alone.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRNONEB.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS PRNONEB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRNONMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRNONEB
<<         PROPERTY WEIGHT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PRNONMB.
