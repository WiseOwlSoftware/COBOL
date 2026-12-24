      *>--- conformance-case
      *> id: suite14_flag_02_method_invocation_control
      *> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not
      *> specified, the default for all options is off." The control of
      *> suite14_flag_02_method_invocation: the same program without
      *> the directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       CLASS-ID. WJXNJQHKC INHERITS FROM BASE.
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
       END CLASS WJXNJQHKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WJXNJQHC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WJXNJQHKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WJXNJQHKC.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>TURN EC-PROGRAM CHECKING ON
           INVOKE WJXNJQHKC "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM WJXNJQHC.
