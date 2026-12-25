      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-2
      *> rules: [2002-GR-14.8.45.3-2, 2014-GR-14.9.45.3-2,
      *>    GR-14.9.49.4-13, GR-14.9.49.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.45.3 GR2 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR2:
      *> a statement in an active USE procedure raising an exception
      *> that "would cause the execution of" that same procedure sets
      *> EC-FLOW-USE; an ON SIZE ERROR phrase sends it to the phrase
      *> instead; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE EC-FLOW-USE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       01 Y PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FLOW-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-USE.
       FLOW-PARA.
           DISPLAY "FLOW-USE"
           IF FUNCTION EXCEPTION-STATUS = "EC-FLOW-USE"
               DISPLAY "STATUS OK"
           END-IF
           STOP RUN.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN USE"
           ADD 1 TO Y
           DISPLAY "NOT REACHED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           COMPUTE X = X + 1
           DISPLAY "DONE"
           STOP RUN.
