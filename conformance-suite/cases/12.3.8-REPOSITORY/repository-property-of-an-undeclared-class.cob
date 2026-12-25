      *>--- conformance-case
      *> id: repository-property-of-an-undeclared-class
      *> rules: [SR-12.3.8.3-16]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: repository-property-of-an-undeclared-class-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR16 b) - the property shall be "part of one
      *> of the classes or interfaces that are declared in this
      *> REPOSITORY paragraph". AMOUNT is a property of RPUHAS, which
      *> is in the compilation group and not in the paragraph; RPUNOT,
      *> which the paragraph declares, does not have it.
      *> Fails if a compiler takes the property of any class of the
      *> compilation group.
       IDENTIFICATION DIVISION.
       CLASS-ID. RPUHAS.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS RPUHAS.
       IDENTIFICATION DIVISION.
       CLASS-ID. RPUNOT.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WEIGHT PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS RPUNOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPUMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RPUNOT
<<         PROPERTY AMOUNT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPUMN.
