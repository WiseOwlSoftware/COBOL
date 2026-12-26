      *>--- conformance-case
      *> id: pb7811_covariant_override_universal_2002
      *> rules: [2002-GR-9.3.5-L2.1, 2002-GR-14.8.22.3-7,
      *>    2002-SR-11.6.2-3, 2002-GR-14.5.12.1.5-T14.48,
      *>    2002-GR-14.5.12.1.5-T14.49, 2002-GR-14.5.12.1.5-T14.51]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7811 - COBOL-2002 relates an OVERRIDE to its
      *> method by name (§2002:11.6.2 SR3 "there shall be a method
      *> with the same name as the method declared by this method
      *> definition defined in a superclass"), so S6B's M, which
      *> returns an S6Z, overrides S6A's M, which returns an S6X,
      *> an S6Z's superclass. §2002:9.3.5: "if a method with the
      *> method-name specified in the invocation is defined in the
      *> class of the object, that method is bound", so the
      *> universal INVOKE binds S6B's M and its own description is
      *> the one compared with the RETURNING item: an S6Z conforms
      *> to an S6Z and no exception is set. A comparison with the
      *> description of S6A's M sets one (HANDLED=...). The typed
      *> INVOKE through an S6A reference binds the same method.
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
