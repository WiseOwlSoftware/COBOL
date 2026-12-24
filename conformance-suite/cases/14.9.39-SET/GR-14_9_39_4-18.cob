      *>--- conformance-case
      *> id: GR-14_9_39_4-18
      *> rules: [GR-14.9.39.4-18, 2014-GR-14.9.35.3-18]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR18 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.39.4 GR18) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PTR     USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NULL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       NULL-ERR-PARA.
           DISPLAY "EC-DATA-PTR-NULL"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SET WS-PTR TO NULL
           SET WS-PTR UP BY 1
           DISPLAY "DONE"
           STOP RUN.
