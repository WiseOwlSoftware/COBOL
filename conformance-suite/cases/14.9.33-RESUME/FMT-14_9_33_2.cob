      *>--- conformance-case
      *> id: FMT-14_9_33_2
      *> rules: [FMT-14.9.33.2, DOC-A.4.12-1]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.33.2 (RESUME statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESUMET.
       >>TURN EC-SIZE CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-ERR-PARA.
           DISPLAY "HANDLER"
           RESUME AT RECOVERY-PARA.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           MOVE 99 TO X
           ADD 1 TO X
           DISPLAY "NOT REACHED"
           STOP RUN.
       RECOVERY-PARA.
           DISPLAY "RESUMED"
           STOP RUN.
