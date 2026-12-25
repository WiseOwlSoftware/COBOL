      *>--- conformance-case
      *> id: super_of_a_class_without_the_method
      *> rules: [GR-8.4.3.8.4-4, 2014-GR-8.4.2.8.3-4,
      *>    2002-GR-8.4.2.8.3-4, SR-14.9.23.3-4,
      *>    2014-SR-14.9.22.2-4, 2002-SR-14.8.22.2-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.8.3 GR4 (§2014:8.4.2.8.3 GR4): "If class-name-1 is
      *> specified, the search for the method shall include only those
      *> methods defined for class-name-1." §2023:8.4.3.8.4 GR4 says it
      *> of object-class-name-1. SNMC inherits from SNMA and SNMB. MB is
      *> a method of SNMB, so the syntax rule of INVOKE on SUPER holds:
      *> "literal-1 shall be the name of a method contained in the
      *> instance interface of a class inherited by the class containing
      *> the INVOKE statement" (§2023:14.9.23.3 SR4i). SNMA has no MB,
      *> and "If the method is not found or the resources necessary to
      *> execute the method are not available, the EC-OO-METHOD
      *> exception condition is set to exist" (§2023:14.9.23.4 GR7b).
      *> Fails if SNMA is searched first and SNMB after it.
        >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNMMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SNMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE SNMC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SNMC "NEW" RETURNING O.
           INVOKE O "GO-IT".
           STOP RUN.
       END PROGRAM SNMMAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. SNMA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MA".
       END METHOD MA.
       END OBJECT.
       END CLASS SNMA.

       IDENTIFICATION DIVISION.
       CLASS-ID. SNMB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MB".
       END METHOD MB.
       END OBJECT.
       END CLASS SNMB.

       IDENTIFICATION DIVISION.
       CLASS-ID. SNMC INHERITS FROM SNMA SNMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SNMA
           CLASS SNMB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GO-IT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "NOT FOUND".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE SNMA OF SUPER "MA".
           INVOKE SNMB OF SUPER "MB".
           INVOKE SNMA OF SUPER "MB".
           DISPLAY "AFTER".
       END METHOD GO-IT.
       END OBJECT.
       END CLASS SNMC.
