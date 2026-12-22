      *>--- conformance-case
      *> id: pb7819-active-class-content-only-subclass
      *> rules: [GR-14.8.2.3.3-2, 2014-SR-14.8.1.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7819 - ISO 14.8.2.3.3, ACTIVE-CLASS paragraph, 2):
      *> the receiving operand of the SET is described with "that
      *> object-class-name and the ONLY phrase", the class the method is
      *> invoked with. The argument is described with a subclass of it
      *> and ONLY, and 14.9.39.3 SR12 a) 1. asks the same class-name of
      *> both: COBOL0828. The control is
      *> pb7819_active_class_content_only, step 7, where the method is
      *> invoked with the subclass.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819O INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "M".
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS Q7819O.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819OS INHERITS Q7819O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819O.
       END CLASS Q7819OS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q7819OM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819O
           CLASS Q7819OS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE Q7819O ONLY.
       01 A USAGE OBJECT REFERENCE Q7819OS ONLY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE Q7819O "NEW" RETURNING X
           SET A TO NULL
           INVOKE X "M" USING BY CONTENT A
           STOP RUN.
       END PROGRAM Q7819OM.
