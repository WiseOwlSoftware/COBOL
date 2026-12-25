      *>--- conformance-case
      *> id: g2014-subclass-parameter-of-other-class
      *> rules: [SR-9.3.9-p3, 2014-SR-9.3.9-p3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: g2014-subclass-parameter-of-other-class-control
      *> source-format: fixed
      *>---
      *> §2023:9.3.9 p3 - "The interface of a subclass shall always
      *> conform to the interface of the inherited classes": the method
      *> M that OPCLASSB overrides has a parameter that is an object
      *> reference of the class C1, and the parameter of its own M is a
      *> universal one.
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
