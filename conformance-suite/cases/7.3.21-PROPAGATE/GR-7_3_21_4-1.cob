      *>--- conformance-case
      *> id: GR-7_3_21_4-1
      *> rules: [GR-7.3.21.4-1, GR-7.3.25.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.21.4 GR1 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.21.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EC-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       EC-PARA.
           DISPLAY "CAUGHT IN MAIN"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "PROPSUB"
           DISPLAY "MAIN END"
           STOP RUN.
       END PROGRAM PROPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 99 VALUE 99.
       PROCEDURE DIVISION.
           COMPUTE WS-X = WS-X + 1
           GOBACK.
       END PROGRAM PROPSUB.
