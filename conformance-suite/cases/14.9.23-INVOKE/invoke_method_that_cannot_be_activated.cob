      *>--- conformance-case
      *> id: invoke_method_that_cannot_be_activated
      *> rules: [2002-GR-14.8.22.3-7]
      *> accept: [2002]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.22.3 GR7, with checking on in the program and in the
      *> class.
      *> b: "If the method is not found", EC-OO-METHOD is set to exist.
      *> The class has no method NOPE.
      *> c: U is a universal object reference and the argument W8 has
      *> eight characters where the formal parameter of SHOW has four.
      *> That violates the rules for conformance, so EC-OO-UNIVERSAL is
      *> set to exist and SHOW is not executed.
      *> The USE procedure displays the name of the condition and
      *> resumes at the next statement. With W4, an argument of four
      *> characters, SHOW is executed.
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVFAIL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVFAILC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O  USAGE OBJECT REFERENCE INVFAILC.
       01  U  USAGE OBJECT REFERENCE.
       01  W4 PIC X(4) VALUE "ABCD".
       01  W8 PIC X(8) VALUE "EFGHIJKL".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE INVFAILC "NEW" RETURNING O
           SET U TO O
           DISPLAY "1"
           INVOKE U "NOPE"
           DISPLAY "2"
           INVOKE U "SHOW" USING W8
           DISPLAY "3"
           INVOKE U "SHOW" USING W4
           DISPLAY "END"
           STOP RUN.
       END PROGRAM INVFAIL.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVFAILC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "SHOW " L.
       END METHOD SHOW.
       END OBJECT.
       END CLASS INVFAILC.
