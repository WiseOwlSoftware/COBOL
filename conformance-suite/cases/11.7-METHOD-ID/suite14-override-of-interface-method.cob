      *>--- conformance-case
      *> id: suite14-override-of-interface-method
      *> rules: [SR-11.7.3-3, 2014-SR-11.7.2-3, 2002-SR-11.6.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_implemented_method_without_override
      *> source-format: fixed
      *>---
      *> §2014:11.7.2 SR3: "there shall be a method with the same method
      *> resolution signature as the method declared by this method
      *> definition defined in a superclass"
      *> The method exists in an interface the class implements and in
      *> no superclass, so OVERRIDE may not be written.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1YQKKQWA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1YQKKQWA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1YQKKQWK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1YQKKQWA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1YQKKQWA.
       PROCEDURE DIVISION.
<<     METHOD-ID. W OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W1YQKKQWK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YQKKQW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1YQKKQWK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1YQKKQWK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1YQKKQWK "NEW" RETURNING O
           INVOKE O "W"
           STOP RUN.
       END PROGRAM W1YQKKQW.
