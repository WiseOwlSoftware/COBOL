      *>--- conformance-case
      *> id: SR-14_9_33_3-2
      *> rules: [SR-14.9.33.3-2, 2014-SR-14.9.31.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.33.3 SR2 (RESUME statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESUMET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN DECLARATIVE"
           RESUME AT AFTER-PARA.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "START"
           ADD 1 TO X
           DISPLAY "NOT REACHED"
           STOP RUN.
       AFTER-PARA.
           DISPLAY "RESUMED"
           STOP RUN.
