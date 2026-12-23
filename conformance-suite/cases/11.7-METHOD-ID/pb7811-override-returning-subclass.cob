      *>--- conformance-case
      *> id: pb7811-override-returning-subclass
      *> rules: [2014-SR-11.7.2-3, SR-11.7.3-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7811 - "If the OVERRIDE phrase is specified,
      *> there shall be a method with the same method resolution
      *> signature as the method declared by this method definition
      *> defined in a superclass" (§2014:11.7.2 SR3, §2023:11.7.3
      *> SR3). The signature has the USAGE clause of the returning
      *> item: S6B's M returns an object reference of S6Z, the
      *> inherited M one of S6X, so the OVERRIDE names no such
      *> method: COBOL0838. pb7811_redefinition_by_signature is the
      *> same class without the phrase, and
      *> pb7811_covariant_override_universal_2002 the same class at
      *> COBOL-2002, whose rule asks the name alone.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6X.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6Z INHERITS FROM S6X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6X.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6Z.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS S6X.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE S6X.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-M".
           INVOKE S6X "NEW" RETURNING R.
       END METHOD M.
       END OBJECT.
       END CLASS S6A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6B INHERITS FROM S6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6A
           CLASS S6Z.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE S6Z.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-M".
           INVOKE S6Z "NEW" RETURNING R.
       END METHOD M.
       END OBJECT.
       END CLASS S6B.
