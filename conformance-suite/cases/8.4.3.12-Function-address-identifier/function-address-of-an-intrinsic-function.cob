      *>--- conformance-case
      *> id: function-address-of-an-intrinsic-function
      *> rules: [SR-8.4.3.12.3-2, 2014-SR-8.4.2.12.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: function-address-of-an-intrinsic-function-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.3 SR2 (§2014:8.4.2.12.2 SR2):
      *> "Function-prototype-name-1 shall be a function prototype
      *> specified in the REPOSITORY paragraph." The paragraph
      *> specifies MAX, but as an intrinsic function and not as a
      *> function prototype.
      *> Fails if a compiler takes any function name of the
      *> REPOSITORY paragraph.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M108FAF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION M108FAF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108FA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M108FAF
           FUNCTION MAX INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO M108FAF.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET FP TO ADDRESS OF FUNCTION MAX
           IF FP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "AN ADDRESS"
           END-IF
           STOP RUN.
       END PROGRAM M108FA.
