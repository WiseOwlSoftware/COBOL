      *>--- conformance-case
      *> id: 2002-GR-14_1_3-7
      *> rules: [2002-GR-14.1.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR7 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: 14.1.3 GR7: "The initial value of the
      *> returning item, data-name-2, is undefined." GR6: data-name-2
      *> holds the result returned to the activating element; what the
      *> text leaves to the implementor, which this test does not show:
      *> GR7 "The initial value of the returning item, data-name-2, is
      *> undefined." leaves open what LS-R holds before it is written.
      *> The test also DISPLAYs unedited numeric WS-R, whose form is the
      *> implementor's (undefined: §2002:B.2 item 38); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4) VALUE 9999.
       01 WS-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPROG" RETURNING WS-R
           MOVE WS-R TO WS-E
           DISPLAY "R=" WS-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LS-R.
       SUB-PARA.
           MOVE 7 TO LS-R
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
