      *>--- conformance-case
      *> id: exit_program_in_a_declarative_that_is_not_global
      *> rules: [2002-GR-14.5.12.1.5-T14.17, 2014-GR-14.6.12.1.5-T14.22,
      *>    GR-14.6.13.1.6-T13.33]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6 Table 13: EC-FLOW-GLOBAL-EXIT, "EXIT PROGRAM
      *> in a global Declarative". The USE statement of NGEXITS has no
      *> GLOBAL phrase, so its EXIT PROGRAM returns to the statement
      *> after the CALL although checking for the condition is enabled.
      *> Fails if every EXIT PROGRAM in a declarative procedure raises
      *> the condition: it is fatal, the run unit ends and the second
      *> line is not displayed.
       >>TURN EC-SIZE EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGEXITM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "NGEXITS"
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM NGEXITM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGEXITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN DECLARATIVE"
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           COMPUTE X = X + 1
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM NGEXITS.
