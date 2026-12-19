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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> DISPLAY CNT shows an unedited numeric item (PIC 9), which the
      *> suite's portability rules forbid. The fix MOVEs it to a
      *> numeric-edited item; GR5 itself is shown correctly; by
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
       01 CNT-E PIC Z.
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
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           CANCEL "SUBPGM"
           GOBACK.
       END PROGRAM SUBPGM.
