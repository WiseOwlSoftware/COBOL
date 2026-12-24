      *>--- conformance-case
      *> id: suite14_flag_02_method_invocation
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:7.3.11.3 GR4b.2: "the source element invokes any method."
      *> A TURN directive for EC-PROGRAM in a program that calls no
      *> function and invokes a method is flagged. The warning changes
      *> no result.
       IDENTIFICATION DIVISION.
       CLASS-ID. WJXNJQHK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS WJXNJQHK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WJXNJQH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WJXNJQHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WJXNJQHK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS ON
       >>TURN EC-PROGRAM CHECKING ON
           INVOKE WJXNJQHK "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM WJXNJQH.
