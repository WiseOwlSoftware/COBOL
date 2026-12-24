      *>--- conformance-case
      *> id: suite14-exit-function-in-method
      *> rules: [2002-SR-14.8.13.2-9, 2014-SR-14.9.13.2-9]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite14_exit_function_and_method_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR9 (§2002:14.8.13.2 SR9): "An EXIT FUNCTION
      *> statement may be specified only in a function procedure
      *> division."
      *> EXIT FUNCTION stands in a method procedure division.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W14EXFA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
       FN-P.
           MOVE "GOOD" TO LR.
           EXIT FUNCTION.
           MOVE "BAD " TO LR.
       END FUNCTION W14EXFA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W14EXCA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
       MT-P.
           MOVE "WELL" TO LR.
<<         EXIT FUNCTION.
           MOVE "POOR" TO LR.
       END METHOD GETV.
       END OBJECT.
       END CLASS W14EXCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCD5F741.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W14EXCA
           FUNCTION W14EXFA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE W14EXCA.
       01 R PIC X(4) VALUE "INIT".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION W14EXFA TO R
           DISPLAY "FUNCTION " R
           INVOKE W14EXCA "NEW" RETURNING OB
           INVOKE OB "GETV" RETURNING R
           DISPLAY "METHOD " R
           STOP RUN.
       END PROGRAM WCD5F741.
