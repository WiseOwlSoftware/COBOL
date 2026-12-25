      *>--- conformance-case
      *> id: g2023-repository-property-literal-names-nothing-control
      *> rules: [SR-12.3.8.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of g2023-repository-property-literal-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRNONECK.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS PRNONECK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRNONMCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRNONECK
           PROPERTY AMOUNT AS "AMOUNT".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PRNONMCK.
