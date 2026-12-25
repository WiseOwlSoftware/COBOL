      *>--- conformance-case
      *> id: g2023-repository-property-names-nothing-control
      *> rules: [SR-12.3.8.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of g2023-repository-property-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRNONEBK.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS PRNONEBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRNONMBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRNONEBK
           PROPERTY AMOUNT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PRNONMBK.
