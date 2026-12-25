*>--- conformance-case
*> id: property_name_unique_without_qualification
*> rules: [SR-13.18.42.3-3, 2014-SR-13.18.42.2-3,
*>    2002-SR-13.16.40.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.42.3 SR3: "The PROPERTY clause may be specified
*> only for an elementary item whose name does not require
*> qualification for uniqueness of reference."
*> The control of pb1273-property-name-needs-qualification: the
*> same program with the violation removed (the name of the
*> property subject is unique).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C125.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C5C126.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE C5C126.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE C5C126 "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM C5C125.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5C126 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 M PIC X VALUE "A".
       01 R2.
          05 N PIC 9 VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C5C126.
