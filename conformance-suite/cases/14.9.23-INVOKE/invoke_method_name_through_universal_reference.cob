      *>--- conformance-case
      *> id: invoke_method_name_through_universal_reference
      *> rules: [2014-SR-14.9.22.2-2, SR-14.9.23.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of invoke-zero-length-method-name: literal-1 has four
      *> characters, the name of the method that is executed
      *> (§2023:14.9.23.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVZLEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVZLENC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE INVZLENC.
       01  U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE INVZLENC "NEW" RETURNING O
           SET U TO O
           INVOKE U "SHOW"
           STOP RUN.
       END PROGRAM INVZLEN.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVZLENC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS INVZLENC.
