      *>--- conformance-case
      *> id: 2014-GR-8_4_2_2_3-5-2
      *> rules: [2014-GR-8.4.2.2.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.2.3 GR5 (Function-identifier). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNSEEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           ADD 1 TO WX
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FNSEEX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRMAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNSEEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FNSEEX.
       01 WX PIC 9(4) EXTERNAL.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION FNSEEX
           MOVE 41 TO WX
           MOVE FUNCTION FP (WX) TO R
           DISPLAY "REF=" R
           MOVE 41 TO WX
           MOVE FUNCTION FP (WX + 0) TO R
           DISPLAY "CONTENT=" R
           STOP RUN.
       END PROGRAM PTRMAN.
