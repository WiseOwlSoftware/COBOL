      *>--- conformance-case
      *> id: 2002-GR-7-T2_11-2
      *> rules: [2002-GR-7-T2.11, 2014-GR-7.1-T1.17]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2, the TURN directive: it acts in the
      *> compilation stage, on the structured compilation group
      *> (§2002:7 p4), which does not hold the false path of an >>IF.
      *> A TURN ... CHECKING OFF in a false path leaves the checking
      *> on.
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
