      *>--- conformance-case
      *> id: 2002-SR-14_8_31_2-3
      *> rules: [2002-SR-14.8.31.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.31.2 SR3 (RESUME statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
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
       D-SIZE SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-PARA.
           DISPLAY "HANDLED"
           RESUME AT P-AFTER.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       P-START.
           DISPLAY "START"
           ADD 1 TO N
           DISPLAY "NOT REACHED"
           STOP RUN.
       P-AFTER.
           DISPLAY "RESUMED"
           STOP RUN.
