      *>--- conformance-case
      *> id: FMT-14_9_29_2
      *> rules: [FMT-14.9.29.2, SR-8.10-T3.19]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.29.2 (RAISE statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.29.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER-TEST CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USER-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-TEST.
       USER-ERR-PARA.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-USER-TEST
           DISPLAY "AFTER"
           STOP RUN.
