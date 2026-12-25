      *>--- conformance-case
      *> id: strong14_one_last_exception_status_of_the_run_unit
      *> rules: [2002-GR-14.5.12.1-p2, 2014-GR-14.6.12.1-p2,
      *>    GR-14.6.13.1.1-p3]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 (§2023:14.6.13.1.1): "a last exception status
      *> exists for the entire run unit. It is a conceptual entity that
      *> is set to indicate the last level-3 exception condition that
      *> was raised in the run unit". The called program sees the
      *> condition that its caller raised, and the caller sees the one
      *> that the called program raised after it. A compiler that keeps
      *> a status for each program prints spaces in the called program
      *> and EC-USER-S14LA in the last line. The conditions are
      *> nonfatal, and no exception procedure applies.
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LEA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(14).
       PROCEDURE DIVISION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-S14LA
           CALL "S14LEB"
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "CALLER [" ST "]"
           STOP RUN.
       END PROGRAM S14LEA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LEB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(14).
       PROCEDURE DIVISION.
       SUB-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY "CALLED [" ST "]"
           RAISE EXCEPTION EC-USER-S14LB
           EXIT PROGRAM.
       END PROGRAM S14LEB.
