      *>--- conformance-case
      *> id: g2014-subclass-parameter-of-other-class
      *> rules: [SR-11.7.3-3, 2014-SR-11.7.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: g2014-subclass-parameter-of-other-class-control
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR3 (§2014:11.7.2 SR3): "If the OVERRIDE phrase is
      *> specified, there shall be a method with the same method
      *> resolution signature as the method declared by this method
      *> definition defined in a superclass." The signature has the
      *> USAGE clause of each parameter. The parameter of the inherited
      *> M is an object reference of the class C1B, that of the marked M
      *> a universal one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPB.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINPB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF1B.
       END INTERFACE IF1B.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF2B.
       END INTERFACE IF2B.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS C1B.
       IDENTIFICATION DIVISION.
       CLASS-ID. OPCLASSAB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IF1B
           INTERFACE IF2B
           CLASS C1B
           .
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE C1B.
       PROCEDURE DIVISION USING L.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS OPCLASSAB.
       IDENTIFICATION DIVISION.
       CLASS-ID. OPCLASSBB INHERITS FROM OPCLASSAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OPCLASSAB
           INTERFACE IF1B
           INTERFACE IF2B
           CLASS C1B
           .
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS OPCLASSBB.
