      *>--- conformance-case
      *> id: 2002-GR-7-T2_9-2
      *> rules: [2002-GR-7-T2.9, 2014-GR-7.1-T1.15]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2, the PROPAGATE directive: it acts in the
      *> compilation stage, on the structured compilation group
      *> (§2002:7 p4), which does not hold the false path of an >>IF.
      *> A PROPAGATE OFF in a false path leaves propagation on.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "PROPAGATED"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUBP"
           DISPLAY "NOT PROPAGATED"
           STOP RUN.
       END PROGRAM MAINP.
       >>PROPAGATE ON
       >>IF 1 = 0
       >>PROPAGATE OFF
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           ADD 1 TO X
           DISPLAY "SUBP CONTINUED"
           GOBACK.
       END PROGRAM SUBP.
