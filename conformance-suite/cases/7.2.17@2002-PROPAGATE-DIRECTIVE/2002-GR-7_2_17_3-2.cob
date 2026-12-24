      *>--- conformance-case
      *> id: 2002-GR-7_2_17_3-2
      *> rules: [2002-GR-7.2.17.3-2, 2014-GR-7.3.18.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:7.2.17.3 GR2 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
