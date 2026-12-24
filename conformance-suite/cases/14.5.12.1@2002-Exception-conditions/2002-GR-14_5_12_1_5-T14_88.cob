      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_88
      *> rules: [2002-GR-14.5.12.1.5-T14.88, 2014-DOC-A.4.10-25]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 88 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Non-fatal, checking enabled: 'the associated
      *> declarative is executed. If execution of the declarative
      *> completes normally, execution continues'; the test DISPLAYs
      *> unedited numeric WS-COUNT; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-REPORT-PAGE-LIMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECRPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       PAGE-LIMIT-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-PAGE-LIMIT.
       PAGE-LIMIT-PARA.
           ADD 1 TO WS-COUNT
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-PAGE-LIMIT"
               DISPLAY "STATUS OK"
           ELSE
               DISPLAY "STATUS WRONG"
           END-IF.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "START"
           RAISE EXCEPTION EC-REPORT-PAGE-LIMIT
           IF WS-COUNT = 1
               DISPLAY "CONTINUED 1"
           ELSE
               DISPLAY "CONTINUED WRONG"
           END-IF
           STOP RUN.
