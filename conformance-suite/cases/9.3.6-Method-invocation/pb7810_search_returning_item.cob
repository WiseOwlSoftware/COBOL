      *>--- conformance-case
      *> id: pb7810_search_returning_item
      *> rules: [2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2,
      *>    2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4, 2014-GR-9.3.6-L3.6,
      *>    GR-9.3.6-L3.6, 2014-GR-9.3.6-p9, GR-9.3.6-p9]
      *> accept: {from: 2014}
      *> requires: [A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7810 - §2023:9.3.6 and §2014:9.3.6 with a
      *> returning item. S6A's M returns an S6X (A-M), S6B's M an
      *> S6Z, a subclass of S6X (B-M). S6C inherits S6A S6B, S6D
      *> the reverse. Match rule 6: the returned item "may be a
      *> sending item in a SET statement with the returning item in
      *> the invocation as a receiving item", so RETURNING Z (an
      *> S6Z) matches S6B's M alone, which both classes bind, and
      *> RETURNING X matches both.
      *> "A method invocation is considered to match exactly if all
      *> parameters match exactly": the methods have no parameters,
      *> so each method that matches is an exact match and the
      *> first class in the INHERITS order is bound, A-M for S6C
      *> and B-M for S6D. The returning item's own exactness is
      *> asked only between methods of one class ("If two or more
      *> methods in a class match, preference is given"). The
      *> universal INVOKE binds the same methods.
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
           CLASS S6B.
       IDENTIFICATION DIVISION.
       OBJECT.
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
