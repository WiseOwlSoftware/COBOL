      *>--- conformance-case
      *> id: strong14_stop_in_a_declarative
      *> rules: [GR-14.6.13.1.2-1, 2014-GR-14.6.12.1.1-1,
      *>    2002-GR-14.5.12.1.1-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.2: a declarative procedure completes normally
      *> if none of these occur: "An EXIT PROGRAM, GOBACK, RESUME, or
      *> STOP statement that is specified in this function, method, or
      *> program is executed". Both conditions are nonfatal. The first
      *> procedure completes normally, so execution goes on after the
      *> RAISE. The second one executes STOP RUN in a paragraph it
      *> performs: it does not complete, and nothing after it runs.
       >>TURN EC-USER-ONE EC-USER-TWO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DST.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ONE.
       D-1-P.
           DISPLAY "USE ONE".
       D-2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-TWO.
       D-2-P.
           DISPLAY "USE TWO"
           PERFORM D-2-END
           DISPLAY "NOT REACHED 1".
       D-2-END.
           STOP RUN.
       D-2-LAST.
           DISPLAY "NOT REACHED 2".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-ONE
           DISPLAY "AFTER ONE"
           RAISE EXCEPTION EC-USER-TWO
           DISPLAY "NOT REACHED 3"
           STOP RUN.
