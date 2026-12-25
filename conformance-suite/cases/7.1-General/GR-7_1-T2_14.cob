      *>--- conformance-case
      *> id: GR-7_1-T2_14
      *> rules: [GR-7.1-T2.14, 2014-GR-7.1-T1.15, 2002-GR-7-T2.9]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.1 table: PROPAGATE acts in the compilation stage; an
      *> OFF in a false path leaves propagation on.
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
