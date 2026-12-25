      *>--- conformance-case
      *> id: 2002-GR-8_8_4_3-1
      *> rules: [2002-GR-8.8.4.3-1, 2014-GR-8.8.4.3-p1,
      *>    2002-GR-8.8.4.3-p1, 2002-GR-13.16.20.3-1,
      *>    2014-GR-13.18.22.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.3 GR1 (Conditional expressions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. COUNTIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 ARG PIC 9.
       01 RES PIC 9.
       PROCEDURE DIVISION USING ARG RETURNING RES.
           ADD 1 TO CNT
           MOVE ARG TO RES
           GOBACK.
       END FUNCTION COUNTIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHORTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION COUNTIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) EXTERNAL.
       01 W-ONE PIC 9 VALUE 1.
       01 W-TWO PIC 9 VALUE 2.
       01  CNT-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE 0 TO CNT
           IF W-ONE = W-TWO AND COUNTIT (1) = 1
               DISPLAY "A TRUE"
           ELSE
               DISPLAY "A FALSE"
           END-IF
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           IF W-ONE = W-ONE OR COUNTIT (1) = 1
               DISPLAY "B TRUE"
           ELSE
               DISPLAY "B FALSE"
           END-IF
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           IF W-ONE = W-ONE AND COUNTIT (1) = 1
               DISPLAY "C TRUE"
           ELSE
               DISPLAY "C FALSE"
           END-IF
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E
           STOP RUN.
       END PROGRAM SHORTC.
