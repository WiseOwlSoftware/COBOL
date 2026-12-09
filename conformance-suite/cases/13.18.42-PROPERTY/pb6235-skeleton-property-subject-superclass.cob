      *>--- conformance-case
      *> id: pb6235-skeleton-property-subject-superclass
      *> rules: [SR-13.18.42.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6235 - ISO/IEC 1989:2023 section 13.18.42.3 SR4:
      *> "The data-name for the subject of the entry shall not be the
      *> same as a property-name defined in a superclass."
      *>   cite.py: OK  13.18.42.3 SR4  (Syntax rules)
      *> P6235DB defines the property P with the PROPERTY clause; the
      *> parameterized, unexpanded P6235DS (USING T) inherits from it
      *> and its PROPERTY subject is also P.  COBOL2563 at the P entry,
      *> as in a class with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235DM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6235DM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235DB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6235DB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235DS INHERITS FROM P6235DB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6235DB
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC 9 VALUE 2 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6235DS.
