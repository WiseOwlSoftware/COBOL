      *>--- conformance-case
      *> id: debugging-mode-of-one-program-alone-85
      *> rules: [1985-GR-XV.2.1.3-2]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.2.1.3 GR2: "If the WITH DEBUGGING MODE clause is not
      *> specified in the SOURCE-COMPUTER paragraph of the
      *> Configuration Section of a program, any USE FOR DEBUGGING
      *> statements and all associated debugging sections are compiled
      *> as if they were comment lines."
      *> DBGONE has the clause. DBGTWO, a separately compiled program
      *> after it in the source, has a SOURCE-COMPUTER paragraph
      *> without the clause, so its debugging section is a comment: the
      *> text of the section is no COBOL, and its paragraph-name DBG-P
      *> stands in the MAIN section again.
      *> The section of DBGONE displays nothing, so the result is the
      *> same whether the object time switch is on or off.
      *> Fails if the debugging mode, once DBGONE has set it, holds for
      *> the next program of the source: the section of DBGTWO is then
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P1.
       DBG-P.
           MOVE 2 TO W.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DISPLAY "ONE".
           CALL "DBGTWO".
           STOP RUN.
       END PROGRAM DBGONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON NO-SUCH-PROCEDURE.
       DBG-P.
           MOVE UNDEFINED-NAME TO DEBUG-NAME
           THIS IS NO STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DISPLAY "TWO".
       DBG-P.
           DISPLAY "TWO DBG-P".
           EXIT PROGRAM.
       END PROGRAM DBGTWO.
