      *>--- conformance-case
      *> id: 2002-GR-14_8_31_3-3
      *> rules: [2002-GR-14.8.31.3-3, 2014-GR-14.9.31.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.31.3 GR3 (RESUME statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESUMEGO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       01 Q PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       ZD-PARA.
           DISPLAY "HANDLED"
           RESUME AT RECOVER-PARA.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       P1.
           MOVE 0 TO D
           DIVIDE 10 BY D GIVING Q
           DISPLAY "NOT RESUMED HERE"
           STOP RUN.
       RECOVERY-LOGIC SECTION.
       RECOVER-PARA.
           DISPLAY "RESUMED AT RECOVER-PARA"
           STOP RUN.
