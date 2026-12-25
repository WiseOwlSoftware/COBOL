      *>--- conformance-case
      *> id: repository-property-of-an-undeclared-class-control
      *> rules: [SR-12.3.8.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of repository-property-of-an-undeclared-class:
      *> the paragraph declares the class that has the property.
       IDENTIFICATION DIVISION.
       CLASS-ID. RPUHASK.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS RPUHASK.
       IDENTIFICATION DIVISION.
       CLASS-ID. RPUNOTK.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WEIGHT PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS RPUNOTK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPUMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RPUHASK
           PROPERTY AMOUNT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPUMNK.
