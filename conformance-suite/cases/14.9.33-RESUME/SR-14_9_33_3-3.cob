      *>--- conformance-case
      *> id: SR-14_9_33_3-3
      *> rules: [SR-14.9.33.3-3, 2014-SR-14.9.31.2-3]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.33.3 SR3 (RESUME statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.33.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESUMET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ZERO PIC 9 VALUE 0.
       01 W-A    PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       ZD-PARA.
           DISPLAY "HANDLER"
           RESUME AT P2.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DIVIDE W-ZERO INTO W-A
           DISPLAY "NOT REACHED".
       P2.
           DISPLAY "RESUMED"
           STOP RUN.
