      *>--- conformance-case
      *> id: RV-15_54_4-1
      *> rules: [RV-15.54.4-1, DOC-A.4.9-5, RV-15.54.1-p2,
      *>    2014-RV-15.50-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.54.4 RV1 (LOCALE-TIME-FROM-SECONDS function). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:15.54.4
      *> RV1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTFSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T1 PIC X(40).
       01 WS-T2 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS (45296) TO WS-T1
           MOVE FUNCTION LOCALE-TIME ("123456") TO WS-T2
           IF WS-T1 = WS-T2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
