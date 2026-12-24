      *>--- conformance-case
      *> id: GR-7_1-p7-expansion
      *> rules: [GR-7.1-p7]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:7.1: a parameterized class is expanded after the text
      *> manipulation stage: its >>IF was decided with V = 1, and the
      *> later redefinition of V does not change what the expansion
      *> holds.
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       CLASS-ID. ELEM-CLASS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS ELEM-CLASS.
       IDENTIFICATION DIVISION.
       CLASS-ID. BOX INHERITS FROM BASE USING PARM-CLASS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PARM-CLASS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       >>IF V = 1
           DISPLAY "CLASS-TEXT V=1"
       >>ELSE
           DISPLAY "AT-EXPANSION V=2"
       >>END-IF
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS BOX.
       >>DEFINE V AS 2 OVERRIDE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN-PROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX
           CLASS ELEM-CLASS
           CLASS MY-BOX EXPANDS BOX USING ELEM-CLASS.
       PROCEDURE DIVISION.
           INVOKE MY-BOX "SHOW"
       >>IF V = 2
           DISPLAY "MAIN V=2"
       >>END-IF
           STOP RUN.
       END PROGRAM MAIN-PROG.
