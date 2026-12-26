      *>--- conformance-case
      *> id: suite02_exception_object_null_and_unchecked
      *> rules: [2002-GR-14.5.12.1-p4, 2014-GR-14.6.12.1-p4,
      *>    GR-14.6.13.1.1-p5]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 p4: when a checked condition is raised, "the
      *> predefined object reference EXCEPTION-OBJECT is set to null"; and
      *> "if checking for an exception that occurs is not enabled, no
      *> exception condition is raised".
      *> RAISE of an object sets EXCEPTION-OBJECT to it. The first STRING
      *> overflows with checking off: no procedure runs. The second one is
      *> checked: the procedure finds NULL there. If the condition left
      *> the reference alone, it would print STILL THE OBJECT.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02EONC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S02EONC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02EONM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02EONC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S02EONC.
       01 X PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT S02EONC.
       D1-P.
           IF EXCEPTION-OBJECT = NULL
               DISPLAY "OBJECT PROCEDURE, NULL"
           ELSE
               DISPLAY "OBJECT PROCEDURE, THE OBJECT"
           END-IF.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D2-P.
           IF EXCEPTION-OBJECT = NULL
               DISPLAY "OVERFLOW PROCEDURE, NULL"
           ELSE
               DISPLAY "OVERFLOW PROCEDURE, STILL THE OBJECT"
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE S02EONC "NEW" RETURNING O
           RAISE O
           STRING "ABCDE" DELIMITED BY SIZE INTO X
           DISPLAY "AFTER THE UNCHECKED STRING"
           >>TURN EC-OVERFLOW-STRING CHECKING ON
           STRING "ABCDE" DELIMITED BY SIZE INTO X
           DISPLAY "AFTER THE CHECKED STRING"
           STOP RUN.
       END PROGRAM S02EONM.
