      *>--- conformance-case
      *> id: SR-14_9_18_3-2
      *> rules: [SR-14.9.18.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.18.3 SR2 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.18.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
       SIZE-PARA.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           CALL "GBSUB"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM GBMAIN.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBSUB.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "IN SUB"
           GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW.
       END PROGRAM GBSUB.
