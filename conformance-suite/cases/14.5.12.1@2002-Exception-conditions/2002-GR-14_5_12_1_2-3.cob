      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_2-3
      *> rules: [2002-GR-14.5.12.1.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.2 GR3 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-HANDLER-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-SIZE-OVERFLOW"
               DISPLAY "PROPAGATED OVERFLOW"
           ELSE
               DISPLAY "OTHER EXCEPTION"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "MAIN START"
           CALL "PROPSUB"
           DISPLAY "MAIN AFTER CALL"
           STOP RUN.
       END PROGRAM PROPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB START"
           ADD 1 TO X
           DISPLAY "SUB AFTER ADD"
           GOBACK.
       END PROGRAM PROPSUB.
