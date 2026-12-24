      *>--- conformance-case
      *> id: SR-14_9_49_3-3
      *> rules: [SR-14.9.49.3-3, 2014-SR-14.9.45.2-3]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.3 SR3 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           PERFORM SHOW-MSG
           RESUME AT RECOVERED.
       SHOW-MSG.
           DISPLAY "SIZE ERROR HANDLED".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "START"
           ADD 1 TO N
           DISPLAY "NOT REACHED"
           STOP RUN.
       RECOVERED.
           DISPLAY "RECOVERED"
           STOP RUN.
