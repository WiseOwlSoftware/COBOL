      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-18
      *> rules: [2002-GR-14.8.35.3-18, 2014-SR-8.10-T1.34,
      *>    2002-SR-8.10-T1.25]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR18 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOC18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SAVED-LOC  USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SAVED-LOC TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO SAVED-LOC
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "RESTORE OK"
           ELSE
               DISPLAY "RESTORE FAILED"
           END-IF
           STOP RUN.
