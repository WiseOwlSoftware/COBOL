*>--- conformance-case
*> id: property_of_an_item_under_no_occurs
*> rules: [SR-13.18.42.3-2, 2014-SR-13.18.42.2-2,
*>    2002-SR-13.16.40.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.42.3 SR2: "The PROPERTY clause shall not be
*> specified for data items subject to an OCCURS clause."
*> The control of pb1273-property-under-occurs: the same program
*> with the violation removed (the group above the property
*> subject has no OCCURS clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C121.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C5C122.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE C5C122.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE C5C122 "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM C5C121.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5C122 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T.
             10 E PIC 9 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C5C122.
