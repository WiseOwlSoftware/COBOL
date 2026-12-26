      *>--- conformance-case
      *> id: RV-15_85_4-2
      *> rules: [RV-15.85.4-2, DOC-A.4.9-1, DOC-A.4.9-11, GR-A.3-25,
      *>    2014-RV-15.6-T22.73, 2014-RV-15.79.3-2, 2014-GR-A.3-19,
      *>    GR-14.6.13.1.6-T13.90, 2014-GR-14.6.12.1.5-T14.65]
      *> accept: {from: 2014}
      *> requires: [A.3-25, A.3-46, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.85.4 RV2 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:15.85.4 RV2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ORD-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
       ORD-ERR-P.
           DISPLAY "EXCEPTION RAISED"
           IF FUNCTION EXCEPTION-STATUS = "EC-ORDER-NOT-SUPPORTED"
               DISPLAY "STATUS OK"
           ELSE
               DISPLAY "STATUS WRONG"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE("ABC" "ABD" 1) TO WS-RESULT
           DISPLAY "LEVEL 1 " WS-RESULT
           MOVE FUNCTION STANDARD-COMPARE("ABC" "ABD" 999)
               TO WS-RESULT
           DISPLAY "NO EXCEPTION"
           STOP RUN.
