      *>--- conformance-case
      *> id: g2002-repository-two-property-specifiers-control
      *> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-two-property-specifiers:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. RPRCLBK INHERITS FROM BASE.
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
       END CLASS RPRCLBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPRMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RPRCLBK
           PROPERTY Z
           PROPERTY Z.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPRMNBK.
