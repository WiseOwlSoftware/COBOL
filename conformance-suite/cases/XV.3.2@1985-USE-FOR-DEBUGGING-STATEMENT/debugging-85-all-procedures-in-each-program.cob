      *>--- conformance-case
      *> id: debugging-85-all-procedures-in-each-program
      *> rules: [1985-SR-XV.3.2.3-7]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR7: "The ALL PROCEDURES phrase can appear only
      *> once in a program." DBGALL1 and DBGALL2 are two programs, each
      *> with the phrase once: accepted. The debugging sections display
      *> nothing, so the result is the same whether the object time
      *> switch is on or off. Fails if the phrase is counted over the
      *> whole source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGALL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       DBG-P.
           MOVE 2 TO W.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DISPLAY "ONE".
           CALL "DBGALL2".
           STOP RUN.
       END PROGRAM DBGALL1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGALL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       DBG-P.
           MOVE 2 TO W.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DISPLAY "TWO".
           EXIT PROGRAM.
       END PROGRAM DBGALL2.
