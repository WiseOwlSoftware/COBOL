      *>--- conformance-case
      *> id: pb6804-second-arm-overrides-new-at-85
      *> rules: [2002-GR-11.2.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The below-edition twin of pb6804_second_arm_overrides_new
      *> (kb/Work PB6804): a class, its INHERITS clause naming two
      *> superclasses and a NEW OVERRIDE, is object orientation, a
      *> COBOL-2002 introduction, so at --std 85 the class definition
      *> itself is refused (COBOL0900). From 2002 it compiles and runs.
       IDENTIFICATION DIVISION.
       CLASS-ID. P685D INHERITS FROM P685B P685C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P685B
           CLASS P685C.
       END CLASS P685D.
       IDENTIFICATION DIVISION.
       CLASS-ID. P685B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P685B.
       IDENTIFICATION DIVISION.
       CLASS-ID. P685C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           INVOKE SUPER "NEW" RETURNING R.
       END METHOD NEW.
       END FACTORY.
       END CLASS P685C.
