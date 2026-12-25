      *>--- conformance-case
      *> id: value-object-of-unrelated-class
      *> rules: [GR-9.3.6-L3.5, 2014-GR-9.3.6-L3.5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A syntax rule of
      *>    INVOKE asks of a typed invocation what this matching rule
      *>    asks"}
      *> control: value_object_of_subclass
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.5: "may be a receiving data item in a SET
      *> statement with the parameter of the invocation as a sending
      *> data item"
      *> The argument is a reference to an object of a class that is not
      *> the class of the parameter or a subclass of it, so a SET
      *> statement could not move it there and no method matches.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. VALOBJFA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE VALOBJFA.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJFX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE VALOBJFA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS VALOBJFA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS VALOBJFX.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJFY INHERITS FROM VALOBJFX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS VALOBJFX.
       END CLASS VALOBJFY.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJFZ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS VALOBJFZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. VALOBJFK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS VALOBJFX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE VALOBJFX.
       PROCEDURE DIVISION USING BY VALUE L.
           IF L = NULL DISPLAY "NULL" ELSE DISPLAY "GIVEN" END-IF.
       END METHOD M.
       END OBJECT.
       END CLASS VALOBJFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOBJF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS VALOBJFK
           CLASS VALOBJFZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE VALOBJFK.
       01 V USAGE OBJECT REFERENCE VALOBJFZ.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE VALOBJFK "NEW" RETURNING O
           INVOKE VALOBJFZ "NEW" RETURNING V
<<         INVOKE O "M" USING BY VALUE V
           STOP RUN.
       END PROGRAM VALOBJF.
