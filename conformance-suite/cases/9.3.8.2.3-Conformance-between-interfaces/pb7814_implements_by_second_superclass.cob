      *>--- conformance-case
      *> id: pb7814_implements_by_second_superclass
      *> rules: [2014-GR-9.3.8.1.2-5, GR-9.3.8.2.3-5,
      *>    2014-GR-9.3.6-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7814 - the interface of a class holds every
      *> method it inherits, and it conforms to an interface when
      *> "for every method in interface-2 there is a method in
      *> interface-1 with the same name that satisfies the
      *> following conditions". S6A's M returns an S6X (A-M), S6B's
      *> M an S6Z, a subclass of S6X (B-M). S6C inherits S6A S6B
      *> and implements S6I, whose M returns an S6Z: S6A's M does
      *> not conform to that prototype (rule 5 c) 2.: "the same
      *> class-name or a subclass of that class-name") and S6B's
      *> does, so S6C implements S6I.
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6P3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6X
           CLASS S6Z
           CLASS S6C
           CLASS S6D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C USAGE OBJECT REFERENCE S6C.
       01 D USAGE OBJECT REFERENCE S6D.
       01 U USAGE OBJECT REFERENCE.
       01 X USAGE OBJECT REFERENCE S6X.
       01 Z USAGE OBJECT REFERENCE S6Z.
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
           INVOKE S6C "NEW" RETURNING C.
           INVOKE S6D "NEW" RETURNING D.
           INVOKE C "M" RETURNING X.
           INVOKE C "M" RETURNING Z.
           INVOKE D "M" RETURNING X.
           INVOKE D "M" RETURNING Z.
           SET U TO C.
           INVOKE U "M" RETURNING X.
           INVOKE U "M" RETURNING Z.
           SET U TO D.
           INVOKE U "M" RETURNING X.
           INVOKE U "M" RETURNING Z.
           STOP RUN.
       END PROGRAM S6P3.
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
       CLASS-ID. S6B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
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
       IDENTIFICATION DIVISION.
       CLASS-ID. S6C INHERITS FROM S6A S6B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6A
           CLASS S6B
           INTERFACE S6I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS S6I.
       END OBJECT.
       END CLASS S6C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6D INHERITS FROM S6B S6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6B
           CLASS S6A.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6D.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S6I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6Z.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE S6Z.
       PROCEDURE DIVISION RETURNING R.
       END METHOD M.
       END INTERFACE S6I.
