      *>--- conformance-case
      *> id: exit_program_raising_last_passes_an_object
      *> rules: [2002-GR-14.8.13.3-3, 2014-GR-14.9.13.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.3 GR3 c) 1. (§2014:14.9.13.3 GR3): with LAST, "If an
      *> exception condition is currently raised, that exception condition
      *> is set to exist in the activating runtime element", and the text
      *> goes on with "If the exception condition is an exception object".
      *> The called program raises an object of A26OBX, a class that its
      *> header names. Its procedure for the class shows SUB OBJECT and
      *> executes EXIT PROGRAM RAISING LAST EXCEPTION, so the procedure for
      *> the class in the calling program is executed. It completes
      *> normally, and execution goes on after the CALL (§2002:14.5.12.1.4).
      *> Fails if LAST passes on an exception-name alone: MAIN OBJECT is
      *> not shown.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26OBX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS A26OBX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26OBM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26OBX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT A26OBX.
       D1-P.
           IF EXCEPTION-OBJECT = NULL
               DISPLAY "NO OBJECT"
           ELSE
               DISPLAY "MAIN OBJECT"
           END-IF.
       END DECLARATIVES.
       M SECTION.
       M1.
           CALL "A26OBS"
           DISPLAY "AFTER"
           GOBACK.
       END PROGRAM A26OBM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26OBS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26OBX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE A26OBX.
       PROCEDURE DIVISION RAISING A26OBX.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT A26OBX.
       D1-P.
           DISPLAY "SUB OBJECT"
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       M1.
           INVOKE A26OBX "NEW" RETURNING O
           RAISE O
           DISPLAY "NOT REACHED".
       END PROGRAM A26OBS.
