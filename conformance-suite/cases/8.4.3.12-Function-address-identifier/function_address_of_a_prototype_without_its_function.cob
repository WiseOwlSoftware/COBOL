      *>--- conformance-case
      *> id: function_address_of_a_prototype_without_its_function
      *> rules: [GR-8.4.3.12.4-4, 2014-GR-8.4.2.12.3-4]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.4 GR4 (§2014:8.4.2.12.3 GR4): "If the
      *> runtime system cannot locate the function, the
      *> EC-FUNCTION-NOT-FOUND exception condition is set to exist
      *> and the value of the address-identifier is the predefined
      *> address NULL."
      *> M108FX is a function prototype of the REPOSITORY paragraph,
      *> and no function of that name is in the run unit. Before
      *> each statement FP holds the address of M108FG, a function
      *> with the same signature.
      *> NAME and PROTOTYPE: without checking for the condition the
      *> address is NULL as well, for the content of an identifier
      *> and for a function-prototype-name.
      *> RAISED and CHECKED: with checking on, the declarative runs,
      *> and after RESUME the pointer is NULL.
      *> Fails if NULL is stored only where the condition is raised
      *> (the pointer keeps the address of M108FG), or if the
      *> address of a function prototype is fixed at compile time,
      *> so that nothing is raised or the program does not run.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M108FX IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
       END FUNCTION M108FX.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. M108FG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION M108FG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M108FX
           FUNCTION M108FG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO M108FG.
       01  WN PIC X(8) VALUE "NOSUCHFN".
       01  LEG PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-NOT-FOUND.
       NF-P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION M108FG
           MOVE "BEFORE" TO LEG
           PERFORM SHOW-P
           SET FP TO ADDRESS OF FUNCTION WN
           MOVE "NAME" TO LEG
           PERFORM SHOW-P
           SET FP TO ADDRESS OF FUNCTION M108FG
           SET FP TO ADDRESS OF FUNCTION M108FX
           MOVE "PROTOTYPE" TO LEG
           PERFORM SHOW-P
           SET FP TO ADDRESS OF FUNCTION M108FG
           >>TURN EC-FUNCTION-NOT-FOUND CHECKING ON
           SET FP TO ADDRESS OF FUNCTION M108FX
           >>TURN EC-FUNCTION-NOT-FOUND CHECKING OFF
           MOVE "CHECKED" TO LEG
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           IF FP = NULL
               DISPLAY LEG "NULL"
           ELSE
               DISPLAY LEG "AN ADDRESS"
           END-IF.
       END PROGRAM M108FM.
