      *>--- conformance-case
      *> id: strong14_fatal_condition_in_a_declarative
      *> rules: [GR-14.6.13.1.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.2: a declarative procedure completes normally
      *> if none of these occur: "or a fatal exception occurs within
      *> the scope of the declarative". EC-USER-ONE is nonfatal, so
      *> after a normal completion the statement after its RAISE would
      *> run. Its procedure divides by zero with checking on and no
      *> procedure for EC-SIZE: that is fatal, and the run unit ends
      *> there. If the procedure were taken as complete, AFTER ONE
      *> would print.
       >>TURN EC-USER-ONE EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ONE.
       D-1-P.
           DISPLAY "USE ONE"
           DIVIDE Z INTO Q
           DISPLAY "NOT REACHED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "START"
           RAISE EXCEPTION EC-USER-ONE
           DISPLAY "AFTER ONE"
           STOP RUN.
