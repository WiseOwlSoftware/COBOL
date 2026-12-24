      *>--- conformance-case
      *> id: GR-14_6_13_1_3-6
      *> rules: [GR-14.6.13.1.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.3 GR6 (Exception conditions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.6.13.1.3 GR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       ZD-ERR-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-SIZE-ZERO-DIVIDE"
               DISPLAY "CAUGHT EC-SIZE-ZERO-DIVIDE"
           ELSE
               DISPLAY "CAUGHT OTHER"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           CALL "SUB1"
           DISPLAY "MAIN AFTER"
           STOP RUN.
       END PROGRAM MAIN1.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 0.
       01 Z PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "SUB BEFORE"
           COMPUTE X = 1 / Z
           DISPLAY "SUB AFTER"
           GOBACK.
       END PROGRAM SUB1.
