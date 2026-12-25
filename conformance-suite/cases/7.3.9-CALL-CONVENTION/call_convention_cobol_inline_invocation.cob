      *>--- conformance-case
      *> id: call_convention_cobol_inline_invocation
      *> rules: [GR-7.3.9.3-2, 2014-GR-7.3.8.2-2, 2002-GR-7.2.8.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.9.3 GR2 (§2014:7.3.8.2, §2002:7.2.8.2): the directive
      *> determines how the method-name of an inline method invocation
      *> is processed by the compiler. "When COBOL is specified, that
      *> program-name or method-name is treated as a COBOL word that
      *> maps to the externalized name of the method to be invoked".
      *> The invocation writes "give" and the METHOD-ID paragraph GIVE:
      *> one COBOL word.
      *> Fails if the letters of the literal are taken as they stand.
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       CLASS-ID. GIVER.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "YES" TO R
           GOBACK.
       END METHOD GIVE.
       END FACTORY.
       END CLASS GIVER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCINLINE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GIVER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GOT PIC X(3) VALUE "NO".
       PROCEDURE DIVISION.
           MOVE GIVER :: "give" TO GOT
           DISPLAY GOT
           STOP RUN.
       END PROGRAM CCINLINE.
