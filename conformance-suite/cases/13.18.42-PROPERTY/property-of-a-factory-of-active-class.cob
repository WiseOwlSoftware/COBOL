      *>--- conformance-case
      *> id: property-of-a-factory-of-active-class
      *> rules: [SR-13.18.42.3-6, 2014-SR-13.18.42.2-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: property_of_an_object_reference
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR6 (§2014:13.18.42.2 SR6): "The PROPERTY
      *> clause shall not be specified for data items of usage object
      *> reference described with an ACTIVE-CLASS phrase." The phrase
      *> stands behind FACTORY OF. Fails if only the description
      *> without FACTORY OF is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFACTM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PFACTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE PFACTC.
       PROCEDURE DIVISION.
       M-P.
           INVOKE PFACTC "NEW" RETURNING A.
           STOP RUN.
       END PROGRAM PFACTM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PFACTC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  O USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       M-P.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PFACTC.
