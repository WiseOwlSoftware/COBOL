      *>--- conformance-case
      *> id: value-object-of-unrelated-class
      *> rules: [2002-SR-14.8.22.2-5, SR-14.9.23.3-5,
      *>    2014-SR-14.9.22.2-5, SR-14.8.2.3.3-p2,
      *>    2014-SR-14.8.1.2.2-p2, 2002-SR-14.7.1.2.2-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value_object_of_subclass
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR5 c) (§2023:14.9.23.3 SR5, §2002:14.8.22.2
      *> SR5): "The rules for conformance as specified in 14.8,
      *> Conformance for parameters and returning items, apply." For a
      *> parameter that is an object reference they are those of a SET
      *> statement with the argument as the sending operand
      *> (§2014:14.8.1.2.2). The argument is a reference to an object of
      *> a class that is not the class of the parameter or a subclass
      *> of it. Fails if any object reference conforms to another.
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
