      *>--- conformance-case
      *> id: GR-14_9_39_4-21
      *> rules: [GR-14.9.39.4-21, DOC-A.4.9-1, DOC-A.4.9-9,
      *>    SR-8.10-T2.15, 2014-GR-14.9.35.3-21, 2014-SR-8.10-T1.34]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR21 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SAVED-LOC USAGE POINTER.
       PROCEDURE DIVISION.
           SET SAVED-LOC TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO SAVED-LOC
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "RESTORE OK"
           ELSE
               DISPLAY "RESTORE FAILED"
           END-IF
           STOP RUN.
