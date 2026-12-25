      *>--- conformance-case
      *> id: g2002-repository-two-property-specifiers
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-two-property-specifiers-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR1 - "all the specifications for that name
      *> shall be identical": the first specifier of Z has no literal
      *> and the second has one.
       IDENTIFICATION DIVISION.
       CLASS-ID. RPRCLB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 7 PROPERTY.
       01 Y PIC 9 VALUE 8 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS RPRCLB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPRMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RPRCLB
           PROPERTY Z
<<         PROPERTY Z AS "Y".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPRMNB.
