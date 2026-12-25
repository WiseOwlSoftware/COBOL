      *>--- conformance-case
      *> id: GR-7_1-T2_18
      *> rules: [GR-7.1-T2.18, 2014-GR-7.1-T1.17, 2002-GR-7-T2.11]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.1 table: TURN acts in the compilation stage; an OFF
      *> in a false path leaves checking on.
       >>TURN EC-SIZE CHECKING ON
       >>IF 1 = 0
       >>TURN EC-SIZE CHECKING OFF
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "CHECKED"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           ADD 1 TO X
           DISPLAY "NOT CHECKED"
           STOP RUN.
       END PROGRAM TURNF.
