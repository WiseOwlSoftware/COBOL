      *>--- conformance-case
      *> id: property-named-as-a-set-method-of-the-superclass
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property_not_named_as_a_set_method_of_the_superclass
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR4, §2014:13.18.42.2 SR4,
      *> §2002:13.16.40.2 SR4: "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass." The superclass defines the property-name Q by a
      *> SET PROPERTY method alone. Fails if only the GET PROPERTY
      *> methods and the PROPERTY clauses of the superclass are asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSETSMR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PSETSSR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE PSETSSR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PSETSSR "NEW" RETURNING S
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSETSMR.

       IDENTIFICATION DIVISION.
       CLASS-ID. PSETSBR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-Q PIC 9.
       PROCEDURE DIVISION USING LS-Q.
       Q-PARA.
           MOVE LS-Q TO V.
       END METHOD.
       END OBJECT.
       END CLASS PSETSBR.

       IDENTIFICATION DIVISION.
       CLASS-ID. PSETSSR INHERITS FROM PSETSBR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PSETSBR.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 Q PIC 9 VALUE 2 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PSETSSR.
