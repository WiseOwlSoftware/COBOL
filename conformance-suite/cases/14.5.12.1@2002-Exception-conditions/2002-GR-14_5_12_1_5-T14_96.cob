      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_96
      *> rules: [2002-GR-14.5.12.1.5-T14.96]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 96 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 14 row 96: EC-SCREEN-LINE-NUMBER | NF.
      *> NF GR2: if the declarative completes normally, execution
      *> continues as specified in the statement for normal execution;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1 makes the screen section and screen
      *> ACCEPT/DISPLAY 'dependent on the functionality of the
      *> processor'; terminal size is the processor's, so the natural
      *> raising of this condition is not portable. Only its name and NF
      *> category, via RAISE, are (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SCREEN-LINE-NUMBER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSCRLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SCR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-LINE-NUMBER.
       SCR-ERR-PARA.
           DISPLAY "DECLARATIVE ENTERED"
           IF FUNCTION EXCEPTION-STATUS = "EC-SCREEN-LINE-NUMBER"
               DISPLAY "STATUS OK"
           ELSE
               DISPLAY "STATUS WRONG"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE RAISE"
           RAISE EXCEPTION EC-SCREEN-LINE-NUMBER
           DISPLAY "AFTER RAISE"
           STOP RUN.
