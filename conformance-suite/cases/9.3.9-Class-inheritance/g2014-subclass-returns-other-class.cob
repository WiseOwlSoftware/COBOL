      *>--- conformance-case
      *> id: g2014-subclass-returns-other-class
      *> rules: [SR-9.3.9-p3, 2014-SR-9.3.9-p3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: g2014-subclass-returns-other-class-control
      *> source-format: fixed
      *>---
      *> §2023:9.3.9 p3 - "The interface of a subclass shall always
      *> conform to the interface of the inherited classes": the method
      *> M that ORCLASSB overrides returns an object reference of the
      *> class C1, and its own M returns a universal one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPC.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINPC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF1C.
       END INTERFACE IF1C.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF2C.
       END INTERFACE IF2C.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS C1C.
       IDENTIFICATION DIVISION.
       CLASS-ID. ORCLASSAB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IF1C
           INTERFACE IF2C
           CLASS C1C
           .
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE C1C.
       PROCEDURE DIVISION RETURNING L.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS ORCLASSAB.
       IDENTIFICATION DIVISION.
       CLASS-ID. ORCLASSBB INHERITS FROM ORCLASSAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ORCLASSAB
           INTERFACE IF1C
           INTERFACE IF2C
           CLASS C1C
           .
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING L.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS ORCLASSBB.
