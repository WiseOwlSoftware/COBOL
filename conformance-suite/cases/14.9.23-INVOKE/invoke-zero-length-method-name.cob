      *>--- conformance-case
      *> id: invoke-zero-length-method-name
      *> rules: [2014-SR-14.9.22.2-2, SR-14.9.23.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: invoke_method_name_through_universal_reference
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR2: "Literal-1 shall be of class alphanumeric
      *> or national and shall not be a zero-length literal." U is a
      *> universal object reference, so no other rule requires literal-1
      *> to be the name of a method.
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
<<         INVOKE U ""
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
