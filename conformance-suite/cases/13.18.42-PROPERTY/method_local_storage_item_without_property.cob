*>--- conformance-case
*> id: method_local_storage_item_without_property
*> rules: [SR-13.18.42.3-1, 2014-SR-13.18.42.2-1,
*>    2002-SR-13.16.40.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.42.3 SR1: "The PROPERTY clause may be specified
*> only in the working-storage section of a factory definition or
*> an instance definition."
*> The control of pb1273-property-in-method-storage: the same
*> program with the violation removed (the entry of the method
*> has no PROPERTY clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C119.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C5C120.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE C5C120.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE C5C120 "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM C5C119.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5C120 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C5C120.
