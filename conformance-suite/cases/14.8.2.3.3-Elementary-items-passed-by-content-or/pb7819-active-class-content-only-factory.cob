      *>--- conformance-case
      *> id: pb7819-active-class-content-only-factory
      *> rules: [GR-14.8.2.3.3-2, 2014-SR-14.8.1.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7819 - ISO 14.8.2.3.3, ACTIVE-CLASS paragraph, 2):
      *> the receiving operand of the SET is described with the ONLY
      *> phrase, "where the presence or absence of the FACTORY phrase is
      *> the same as in the formal parameter". The argument is described
      *> FACTORY OF the class the method is invoked with, ONLY, and the
      *> formal parameter ACTIVE-CLASS without FACTORY: 14.9.39.3 SR12
      *> a) 3. refuses that SET, COBOL0828. The control is
      *> pb7819_active_class_content_only, step 8, whose formal
      *> parameter has the phrase.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819F INHERITS BASE.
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
       END CLASS Q7819F.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819FS INHERITS Q7819F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819F.
       END CLASS Q7819FS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q7819FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819F
           CLASS Q7819FS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE Q7819F ONLY.
       01 A USAGE OBJECT REFERENCE FACTORY OF Q7819F ONLY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE Q7819F "NEW" RETURNING X
           SET A TO NULL
           INVOKE X "M" USING BY CONTENT A
           STOP RUN.
       END PROGRAM Q7819FM.
