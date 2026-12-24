      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-15
      *> rules: [2002-GR-14.8.35.3-15, 2014-GR-14.9.35.3-18]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR15 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR15
      *> governs identifier-9 of Format 9 (SET identifier-9 UP/DOWN BY).
      *> The test uses Format 7 (SET ADDRESS OF B TO P2); GR12 only
      *> assigns the address and raises nothing; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       PTR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       PTR-ERR-PARA.
           DISPLAY "EC-DATA-PTR-NULL"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           SET P2 TO NULL
           DISPLAY "BEFORE"
           SET P2 UP BY 1
           DISPLAY "NOT RAISED"
           STOP RUN.
