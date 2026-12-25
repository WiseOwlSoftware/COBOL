      *>--- conformance-case
      *> id: set_object_reference_from_an_only_reference
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 (§2014:14.9.35.2 SR12, §2002:14.8.35.2
      *> SR12) a) 2.: "if the data item referenced by identifier-3 is
      *> described without an ONLY phrase", identifier-4 shall be of
      *> the same class or of a subclass. The ONLY phrase is asked of
      *> the sender by a) 1. alone, for a receiver that has it. B has
      *> no ONLY phrase; D, of the same class, and S, of a subclass,
      *> have it. B refers to the object of D and then to that of S, so
      *> SPEAK displays BASE and DERIVED. Fails if both items must have
      *> the ONLY phrase, or neither.
       IDENTIFICATION DIVISION.
       CLASS-ID. SETONB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS SETONB.
       IDENTIFICATION DIVISION.
       CLASS-ID. SETOND INHERITS FROM SETONB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SETONB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS SETOND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETONLY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SETONB
           CLASS SETOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE SETONB.
       01 D USAGE OBJECT REFERENCE SETONB ONLY.
       01 S USAGE OBJECT REFERENCE SETOND ONLY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SETONB "NEW" RETURNING D
           INVOKE SETOND "NEW" RETURNING S
           SET B TO D
           INVOKE B "SPEAK"
           SET B TO S
           INVOKE B "SPEAK"
           STOP RUN.
       END PROGRAM SETONLY.
