      *>--- conformance-case
      *> id: super-outside-a-method-definition
      *> rules: [SR-8.4.3.8.3-1, 2014-SR-8.4.2.8.2-1,
      *>    2002-SR-8.4.2.8.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: super-outside-a-method-definition-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.8.3 SR1 (§2014:8.4.2.8.2 SR1, §2002:8.4.2.8.2
      *> SR1), of SELF and SUPER: "This identifier format may be
      *> specified only in a method definition." The marked statement
      *> names SUPER in a program.
      *> A compiler that has the rule for SELF alone fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPOUTN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPSBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE SUPSBN.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SUPSBN "NEW" RETURNING O
<<         INVOKE SUPER "SHOW"
           STOP RUN.
       END PROGRAM SUPOUTN.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPSAN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SHOW OF THE SUPERCLASS"
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS SUPSAN.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPSBN INHERITS FROM SUPSAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPSAN.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GO-UP.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SUPER "SHOW"
           GOBACK.
       END METHOD GO-UP.
       END OBJECT.
       END CLASS SUPSBN.
