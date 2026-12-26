      *>--- conformance-case
      *> id: property_of_a_class_and_of_an_object
      *> rules: [2002-FMT-8.4.2.9.1, 2002-SR-8.4.2.1.2-8,
      *>    2002-SR-13.14.2-19, FMT-8.4.3.9.2, 2014-FMT-8.4.2.9.1,
      *>    2002-FMT-8.4.2.1.1, 2014-FMT-8.4.2.1.1, 2002-GR-9.3.5-p4,
      *>    GR-9.3.6-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.9.1: a property OF a class-name is that of the
      *> factory object, a property OF an identifier that of the
      *> object the reference names. The PROPERTY clause makes both
      *> from an entry that has neither a BASED nor a TYPEDEF
      *> clause (§2002:13.14.2 SR19); one entry is described by a
      *> TYPE clause.
      *> CNT is 5 in the factory object. TAG is T0 in every new
      *> object. The program adds 1 to CNT OF PRPCLS: 6
      *> (§2002:8.4.2.9.3 GR3), sets TAG of the first object, and
      *> reads both: X1 and T0, so each object has its own.
      *> Fails if a form is refused, if the class form reaches an
      *> object, or if two objects share the property.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRPCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9(3) VALUE 5 PROPERTY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG-T TYPEDEF PIC X(2).
       01  TAG TYPE TAG-T VALUE "T0" PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PRPCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRPUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRPCLS
           PROPERTY CNT
           PROPERTY TAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE PRPCLS.
       01  O2 USAGE OBJECT REFERENCE PRPCLS.
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PRPCLS "NEW" RETURNING O1
           INVOKE PRPCLS "NEW" RETURNING O2
           MOVE CNT OF PRPCLS TO E
           DISPLAY "CLASS " E
           ADD 1 TO CNT OF PRPCLS
           MOVE CNT OF PRPCLS TO E
           DISPLAY "CLASS " E
           DISPLAY "OBJECT " TAG OF O1
           MOVE "X1" TO TAG OF O1
           DISPLAY "OBJECT " TAG OF O1
           DISPLAY "OTHER " TAG OF O2
           STOP RUN.
       END PROGRAM PRPUSE.
