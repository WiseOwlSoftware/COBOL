      *>--- conformance-case
      *> id: pb9974-property-of-an-item-with-two-subscripts
      *> rules: [SR-8.4.2.3.3-3]
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.3.3 SR3 requires as many subscripts as the
      *> description has OCCURS clauses. TB has one, and two are
      *> written, on the object of a property.
      *> The item is declared and it is an object reference: a report
      *> that TB names nothing, or no object, misleads.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9974K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O-PROP PIC X VALUE "b" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "M".
       END METHOD M.
       END OBJECT.
       END CLASS PB9974K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9974P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9974K
           PROPERTY O-PROP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT TYPEDEF STRONG.
          05 TB USAGE OBJECT REFERENCE PB9974K OCCURS 3.
       01 G TYPE GT.
       PROCEDURE DIVISION.
       P1.
           INVOKE PB9974K "NEW" RETURNING TB OF G (1)
           DISPLAY O-PROP OF TB OF G (1 2)
           STOP RUN.
       END PROGRAM PB9974P.
