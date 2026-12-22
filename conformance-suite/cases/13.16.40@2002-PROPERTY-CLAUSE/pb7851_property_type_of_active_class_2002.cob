      *>--- conformance-case
      *> id: pb7851_property_type_of_active_class_2002
      *> rules: [2002-SR-13.16.40.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7851.
      *> §2002:13.16.40.2 has four syntax rules and none of them
      *> speaks of the ACTIVE-CLASS phrase, which COBOL-2014 adds as
      *> SR6. O is an elementary item (SR3), so its property is legal
      *> here. O is null until it is set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11PRP22.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R11PRP22C
           PROPERTY O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE R11PRP22C.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R11PRP22C "NEW" RETURNING OB.
           SET R TO O OF OB.
           IF R = NULL DISPLAY "NULL" ELSE DISPLAY "SET".
           INVOKE OB "KEEP".
           SET R TO O OF OB.
           IF R = OB DISPLAY "ITSELF" ELSE DISPLAY "OTHER".
           STOP RUN.
       END PROGRAM R11PRP22.

       IDENTIFICATION DIVISION.
       CLASS-ID. R11PRP22C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 O TYPE T PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. KEEP.
       PROCEDURE DIVISION.
       P1.
           SET O TO SELF.
       END METHOD KEEP.
       END OBJECT.
       END CLASS R11PRP22C.
