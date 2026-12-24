      *>--- conformance-case
      *> id: suite14_exit_function_and_method_control
      *> rules: [2002-SR-14.8.13.2-8, 2014-SR-14.9.13.2-8,
      *>    2002-SR-14.8.13.2-9, 2014-SR-14.9.13.2-9]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR8 (§2002:14.8.13.2 SR8): "An EXIT METHOD
      *> statement may be specified only in a method procedure
      *> division."
      *> §2014:14.9.13.2 SR9 (§2002:14.8.13.2 SR9): "An EXIT FUNCTION
      *> statement may be specified only in a function procedure
      *> division."
      *> Each statement stands where its rule permits it and ends its
      *> source element there: the MOVE that follows it is not
      *> executed. EXIT METHOD and EXIT FUNCTION left the language in
      *> 2023.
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
           EXIT METHOD.
           MOVE "POOR" TO LR.
       END METHOD GETV.
       END OBJECT.
       END CLASS W14EXCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1AFFD24.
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
       END PROGRAM W1AFFD24.
