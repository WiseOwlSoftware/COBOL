      *>--- conformance-case
      *> id: pb7806-parameter-name-as-condition-name
      *> rules: [2002-GR-11.2.3-6, 2014-GR-11.3.3-6, GR-11.3.4-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule says
      *>    where the source text of the definition may write the word"}
      *> control: pb7806-parameter-name-as-condition-name-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:11.2.3 GR6: "Parameter-name-1 may be specified within
      *> this class definition only where a class-name or an
      *> interface-name is permitted." T is the parameter-name of the
      *> class, and the level 88 entry declares it a condition-name. The
      *> control names the condition with another word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM PB7806M.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7806C USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
<<        88 T VALUE "A".
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS PB7806C.
