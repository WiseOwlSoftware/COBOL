      *>--- conformance-case
      *> id: RV-15_54_4-2
      *> rules: [RV-15.54.4-2, DOC-A.4.9-5, RV-15.6-T21.48]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.54.4 RV2 (LOCALE-TIME-FROM-SECONDS function). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:15.54.4
      *> RV2) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTFSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(40).
       01 WS-C PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (3723) TO WS-A
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (7384) TO WS-C
           IF WS-A NOT = WS-C
               DISPLAY "DIFFERENT TIMES DIFFER"
           ELSE
               DISPLAY "TIMES NOT DISTINGUISHED"
           END-IF
           IF WS-A NOT = SPACES
               DISPLAY "NONBLANK"
           ELSE
               DISPLAY "BLANK"
           END-IF
           STOP RUN.
