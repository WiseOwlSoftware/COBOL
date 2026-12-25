*>--- conformance-case
*> id: property_of_an_object_reference
*> rules: [SR-13.18.42.3-6, 2014-SR-13.18.42.2-6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:13.18.42.3 SR6: "The PROPERTY clause shall not be
*> specified for data items of usage object reference described
*> with an ACTIVE-CLASS phrase."
*> The control of pb1273-property-active-class: the same program
*> with the violation removed (the object reference has no
*> ACTIVE-CLASS phrase).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C134.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C5C135.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE C5C135.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE C5C135 "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM C5C134.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5C135 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C5C135.
