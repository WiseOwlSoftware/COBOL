      *>--- conformance-case
      *> id: suite14_class_specifier_base
      *> rules: [SR-12.3.8.3-6, 2014-SR-12.3.7.2-6, 2002-SR-12.2.7.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR6: "If the CLASS phrase is specified without
      *> the EXPANDS phrase: ... If literal-1 is not specified, there
      *> shall be information in the external repository for the class
      *> class-name-1."
      *> The legal side, with a class for which every implementation
      *> has the information: "A standard class BASE shall be provided
      *> by the implementation" (§2014:16.1). Nothing depends on when
      *> the external repository is updated for a class of the
      *> compilation group itself, which the user chooses (§2014:8.13).
      *> The New method of BASE creates an object (§2014:16.2.1), so O
      *> is not null after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CLSBA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION.
       MAIN-P.
           SET O TO NULL
           INVOKE BASE "NEW" RETURNING O
           IF O = NULL
               DISPLAY "NULL ?"
           ELSE
               DISPLAY "OBJECT OF BASE"
           END-IF
           STOP RUN.
