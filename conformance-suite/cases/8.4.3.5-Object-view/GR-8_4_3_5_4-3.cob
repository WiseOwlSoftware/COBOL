      *>--- conformance-case
      *> id: GR-8_4_3_5_4-3
      *> rules: [GR-8.4.3.5.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.5.4 GR3 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.3.5.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GetSelf.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD GetSelf.
       METHOD-ID. Tell.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY OK"
           GOBACK.
       END METHOD Tell.
       END FACTORY.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE Counter "GetSelf" RETURNING WS-REF
           INVOKE WS-REF AS FACTORY OF Counter "Tell"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
