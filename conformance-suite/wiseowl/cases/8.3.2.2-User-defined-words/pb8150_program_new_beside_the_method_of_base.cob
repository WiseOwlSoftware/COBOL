      *>--- conformance-case
      *> id: pb8150_program_new_beside_the_method_of_base
      *> rules: [GR-8.3.2.2-L2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8150 - the choice D-EXTERNALIZED-KINDS
      *> (docs/conformance/3): a program with the name NEW stands beside
      *> the method New of the standard class BASE, whose names the
      *> program does not write, and no name identifies two kinds of
      *> entity. The text leaves open whether a name that the user did
      *> not write takes part.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7KNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE R7KNC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R7KNC "NEW" RETURNING A.
           CALL "NEW".
           STOP RUN.
       END PROGRAM R7KNM.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7KNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS R7KNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PROGRAM NEW".
           GOBACK.
       END PROGRAM NEW.
