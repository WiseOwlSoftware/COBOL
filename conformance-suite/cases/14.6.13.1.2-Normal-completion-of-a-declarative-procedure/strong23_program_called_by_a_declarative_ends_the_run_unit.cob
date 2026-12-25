      *>--- conformance-case
      *> id: strong23_program_called_by_a_declarative_ends_the_run_unit
      *> rules: [GR-14.6.13.1.2-2, 2014-GR-14.6.12.1.1-2,
      *>    2002-GR-14.5.12.1.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.2: a declarative procedure does not complete
      *> normally if "Any directly or indirectly activated runtime
      *> element terminates the run unit." The declarative itself calls
      *> S23PDC, which executes STOP RUN. EC-USER-ENDS is nonfatal, so
      *> after a normal completion the statement after RAISE would run.
      *> Fails if STOP RUN of the called program returns to the
      *> declarative (BACK IN THE DECLARATIVE) or if the main program
      *> goes on (AFTER THE RAISE).
       >>TURN EC-USER-ENDS CHECKING ON
       PROGRAM-ID. S23PDM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ENDS.
       D-1-P.
           DISPLAY "DECLARATIVE"
           CALL "S23PDC"
           DISPLAY "BACK IN THE DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "START"
           RAISE EXCEPTION EC-USER-ENDS
           DISPLAY "AFTER THE RAISE"
           STOP RUN.
       END PROGRAM S23PDM.
       PROGRAM-ID. S23PDC.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CALLED PROGRAM"
           STOP RUN.
       END PROGRAM S23PDC.
