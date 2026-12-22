      *>--- conformance-case
      *> id: 2014-FMT-14_9_19_1-2
      *> rules: [2014-FMT-14.9.19.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.19.1 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RFIFPF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       F-MAIN.
           MOVE L-A TO L-R
           GOBACK.
       END FUNCTION RFIFPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFIFP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RFIFPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO RFIFPF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP1 TO ADDRESS OF FUNCTION RFIFPF
           INITIALIZE FP1 FUNCTION-POINTER TO VALUE
           IF FP1 = NULL DISPLAY "NULL" ELSE DISPLAY "SET" END-IF
           STOP RUN.
       END PROGRAM RFIFP.
