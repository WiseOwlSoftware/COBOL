      *>--- conformance-case
      *> id: pb7811_redefinition_by_signature
      *> rules: [2014-SR-11.7.2-4, SR-11.7.3-4, 2014-SR-9.3.9-p3,
      *>    2014-GR-9.3.5.1-p1, 2014-GR-9.3.6-L2.1, GR-9.3.6-L2.1,
      *>    GR-9.3.5.2-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7811 - from COBOL-2014 a method is related to an
      *> inherited one by its method resolution signature, which
      *> has the USAGE clause of the returning item (§2014:9.3.5.2
      *> 6), §2023:9.3.5.3 6)). S6B's M returns an S6Z and the
      *> inherited M of S6A an S6X, so the two signatures differ:
      *> "no inherited method shall have the same method resolution
      *> signature as the method declared by this method
      *> definition" (§2014:11.7.2 SR4 a), §2023:11.7.3 SR4 a))
      *> holds with no OVERRIDE phrase, and the returned S6Z
      *> conforms (SR9). The invocation binds the method of the
      *> class of the object, through a universal reference and
      *> through an S6A one. With OVERRIDE the class is refused
      *> (pb7811-override-returning-subclass).
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6P4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6X
           CLASS S6Z
           CLASS S6A
           CLASS S6B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 Z USAGE OBJECT REFERENCE S6Z.
       01 X USAGE OBJECT REFERENCE S6X.
       01 A USAGE OBJECT REFERENCE S6A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE S6B "NEW" RETURNING U.
           INVOKE U "M" RETURNING Z.
           INVOKE S6B "NEW" RETURNING A.
           INVOKE A "M" RETURNING X.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM S6P4.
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
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE S6Z.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-M".
           INVOKE S6Z "NEW" RETURNING R.
       END METHOD M.
       END OBJECT.
       END CLASS S6B.
