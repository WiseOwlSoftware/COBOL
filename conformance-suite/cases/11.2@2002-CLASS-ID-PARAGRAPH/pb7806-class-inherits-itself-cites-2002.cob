      *>--- conformance-case
      *> id: pb7806-class-inherits-itself-cites-2002
      *> rules: [2002-SR-11.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO 2002 11.2.2 SR3: "Class-name-2 shall not be the name of
      *> the class declared by this class definition." The message
      *> names the metavariable of that rule; 2023 calls it
      *> object-class-name-2.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7806S INHERITS FROM PB7806S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7806S.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB7806S.
