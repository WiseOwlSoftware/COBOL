      *>--- conformance-case
      *> id: GR-7_3_21_4-4
      *> rules: [GR-7.3.21.4-4, 2014-GR-7.3.18.3-4,
      *>    2002-GR-7.2.17.3-4, GR-7.3.21.1-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.21.4 GR4 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:7.3.21.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DECL-SIZE SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
           DISPLAY 'MAIN DECL'.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           DISPLAY 'MAIN START'
           CALL 'PROPSUB'
           DISPLAY 'BACK IN MAIN'
           STOP RUN.
       END PROGRAM PROPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 9.
       >>TURN EC-SIZE CHECKING ON
       PROCEDURE DIVISION.
           DISPLAY 'SUB START'
           ADD 5 TO WS-N
           DISPLAY 'SUB END'
           GOBACK.
       END PROGRAM PROPSUB.
