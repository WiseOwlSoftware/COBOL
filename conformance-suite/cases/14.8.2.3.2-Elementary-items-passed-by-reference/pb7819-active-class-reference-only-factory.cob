      *>--- conformance-case
      *> id: pb7819-active-class-reference-only-factory
      *> rules: [GR-14.8.2.3.2-4, 2014-SR-14.8.1.2.1-4,
      *>    2002-SR-14.7.1.2.1-4]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: strong14-byref-active-class-legal
      *> source-format: fixed
      *>---
      *> kb/Work PB7819 - ISO 14.8.2.3.2 rule 4 b): the argument is
      *> described with an object-class-name and the ONLY phrase, "where
      *> the presence or absence of the FACTORY phrase is the same as in
      *> the formal parameter". The formal parameter is described
      *> FACTORY OF ACTIVE-CLASS and the argument has no FACTORY phrase:
      *> COBOL0828. The control is pb7819_active_class_content_only,
      *> step 9, where neither has the phrase.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819R INHERITS BASE.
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
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "M".
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS Q7819R.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q7819RS INHERITS Q7819R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819R.
       END CLASS Q7819RS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q7819RM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q7819R
           CLASS Q7819RS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE Q7819R ONLY.
       01 A USAGE OBJECT REFERENCE Q7819R ONLY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE Q7819R "NEW" RETURNING X
           SET A TO NULL
<<         INVOKE X "M" USING BY REFERENCE A
           STOP RUN.
       END PROGRAM Q7819RM.
