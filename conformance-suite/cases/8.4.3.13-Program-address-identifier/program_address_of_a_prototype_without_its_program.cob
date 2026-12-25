      *>--- conformance-case
      *> id: program_address_of_a_prototype_without_its_program
      *> rules: [GR-8.4.3.13.4-4, 2014-GR-8.4.2.13.3-4,
      *>    2002-GR-8.4.2.12.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.4 GR4 (§2014:8.4.2.13.3 GR4,
      *> §2002:8.4.2.12.3 GR4): "If the runtime system cannot locate
      *> the program, the EC-PROGRAM-NOT-FOUND exception condition
      *> is set to exist and the value of the address-identifier is
      *> the predefined address NULL."
      *> M108GX is a program prototype of the REPOSITORY paragraph,
      *> and no program of that name is in the run unit. Before each
      *> statement PP holds the address of M108GG.
      *> PROTOTYPE: without checking for the condition the address
      *> is NULL. RAISED and CHECKED: with checking on, the
      *> declarative runs, and after RESUME the pointer is NULL.
      *> Fails if the address of a program prototype is fixed at
      *> compile time, so that nothing is raised or the program does
      *> not run, or if the pointer keeps the address of M108GG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108GX IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM M108GX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108GM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM M108GX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       01  LEG PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
       NF-P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM "M108GG"
           MOVE "BEFORE" TO LEG
           PERFORM SHOW-P
           SET PP TO ADDRESS OF PROGRAM M108GX
           MOVE "PROTOTYPE" TO LEG
           PERFORM SHOW-P
           SET PP TO ADDRESS OF PROGRAM "M108GG"
           >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
           SET PP TO ADDRESS OF PROGRAM M108GX
           >>TURN EC-PROGRAM-NOT-FOUND CHECKING OFF
           MOVE "CHECKED" TO LEG
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           IF PP = NULL
               DISPLAY LEG "NULL"
           ELSE
               DISPLAY LEG "AN ADDRESS"
           END-IF.
       END PROGRAM M108GM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108GG.
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK.
       END PROGRAM M108GG.
