      *>--- conformance-case
      *> id: pop_propagate_restores_on
      *> rules: [GR-7.3.20.4-1, GR-7.3.22.4-1]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR1: "the state of the compiler directive
      *> referenced by the POP directive shall be restored." PUSH saves
      *> PROPAGATE ON, OFF follows, and POP restores ON before the
      *> second program. Its division by zero is fatal and has no
      *> handler there, so automatic propagation (§2023:7.3.21.4 GR2)
      *> raises it in the activating program, whose declarative resumes
      *> after the CALL statement.
      *> Fails if PROPAGATE is still OFF after the POP: the run unit
      *> then ends in the second program.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPPROP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CATCH-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       CATCH-P.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "POPPROP2"
           DISPLAY "AFTER THE CALL"
           STOP RUN.
       END PROGRAM POPPROP.
       >>PROPAGATE ON
       >>PUSH PROPAGATE
       >>PROPAGATE OFF
       >>POP PROPAGATE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPPROP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE THE ERROR"
           COMPUTE R = 1 / Z
           DISPLAY "AFTER THE ERROR"
           GOBACK.
       END PROGRAM POPPROP2.
