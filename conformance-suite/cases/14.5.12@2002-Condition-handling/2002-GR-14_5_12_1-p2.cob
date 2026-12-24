      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p2
      *> rules: [2002-GR-14.5.12.1-p2, 2014-GR-14.6.12.1-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 p2 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LASTEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO N
               ON SIZE ERROR DISPLAY "SIZE"
           END-ADD
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NONE BEFORE SET"
           ELSE
               DISPLAY "EXCEPTION PRESENT"
           END-IF
           SET LAST EXCEPTION TO OFF
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY "STILL PRESENT"
           END-IF
           STOP RUN.
