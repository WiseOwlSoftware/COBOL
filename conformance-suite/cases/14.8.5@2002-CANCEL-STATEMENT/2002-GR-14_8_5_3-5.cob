      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-5
      *> rules: [2002-GR-14.8.5.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR5 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-CANCEL-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPGM"
           CALL "SUBPGM"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CANCEL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-CANCEL-ACTIVE.
       CANCEL-ERR-PARA.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       SUB-PARA.
           ADD 1 TO CNT
           DISPLAY "CNT=" CNT
           CANCEL "SUBPGM"
           GOBACK.
       END PROGRAM SUBPGM.
