      *>--- conformance-case
      *> id: function_of_a_prototype_not_found
      *> rules: [2002-GR-8.4.2.2.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.3 GR5b: "If the function is not found, the
      *> EC-PROGRAM-NOT-FOUND exception condition is set to exist,
      *> the function is not activated, and execution continues as
      *> specified in general rule 5f": the declarative of that
      *> condition is executed. (From 2014 the condition is
      *> EC-FUNCTION-NOT-FOUND.)
      *> The run unit has the prototype of NOFN and no function of
      *> that name. The declarative resumes after the MOVE, which
      *> stored nothing, so Y keeps its 7.
      *> Fails if the condition does not exist, or if the reference
      *> gives a value.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NOFN IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION NOFN.
       >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNOTF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NOFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC X VALUE "7".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
       H-P.
           DISPLAY "NOT FOUND"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION NOFN TO Y
           DISPLAY "Y=" Y
           STOP RUN.
       END PROGRAM FNOTF.
