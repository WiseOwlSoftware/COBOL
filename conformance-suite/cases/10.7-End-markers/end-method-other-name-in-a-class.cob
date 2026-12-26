      *>--- conformance-case
      *> id: end-method-other-name-in-a-class
      *> rules: [SR-10.7.3-5, 2014-SR-10.7.2-5, 2002-SR-10.6.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: end-method-other-name-in-a-class-control
      *> source-format: fixed
      *>---
      *> §2023:10.7.3 SR5 (§2014:10.7.2 SR5, §2002:10.6.2 SR5):
      *> "Method-name-1 shall be identical to the method-name declared
      *> in the corresponding METHOD-ID paragraph."
      *> The method is defined in the factory of a class, so it is no
      *> method prototype of an interface, and it is no property method.
      *> Fails if only the end markers of those two are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDMOW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ENDMOWC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ENDMOWC "HELLO"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM ENDMOW.
       IDENTIFICATION DIVISION.
       CLASS-ID. ENDMOWC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "IN HELLO"
           GOBACK.
<<     END METHOD HELLX.
       END FACTORY.
       END CLASS ENDMOWC.
