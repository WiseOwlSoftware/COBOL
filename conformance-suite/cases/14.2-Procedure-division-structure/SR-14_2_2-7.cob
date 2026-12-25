      *>--- conformance-case
      *> id: SR-14_2_2-7
      *> rules: [SR-14.2.2-7, 2014-SR-14.2.2-7, GR-14.6.13.1.6-T13.153,
      *>    2014-GR-14.6.12.1.5-T14.128]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR7 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text, §2023:14.2.2
      *> SR7) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISEU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X(5) VALUE "NONE ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       USR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ABC.
       USR-ERR-PARA.
           MOVE "RAISD" TO WS-FLAG.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           CALL "RAISEUS"
           DISPLAY WS-FLAG
           STOP RUN.
       END PROGRAM RAISEU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISEUS.
       PROCEDURE DIVISION RAISING EC-USER-ABC.
           DISPLAY "IN SUB"
           GOBACK RAISING EXCEPTION EC-USER-ABC.
       END PROGRAM RAISEUS.
