      *>--- conformance-case
      *> id: g2-exit-raising-last-method-outside-decl
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2-exit-raising-last-method-outside-decl-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR6 (§2002:14.8.13.2 SR6): "The LAST phrase may
      *> be specified only in a declarative procedure." The control
      *> holds the same statement in a declarative procedure. Fails if
      *> EXIT METHOD with LAST outside one is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2EXN62C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
<<         EXIT METHOD RAISING LAST EXCEPTION.
       END METHOD M1.
       END OBJECT.
       END CLASS G2EXN62C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN62D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2EXN62C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2EXN62C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2EXN62C "NEW" RETURNING O.
           INVOKE O "M1".
           DISPLAY "M1 RETURNED".
           STOP RUN.
       END PROGRAM G2EXN62D.
