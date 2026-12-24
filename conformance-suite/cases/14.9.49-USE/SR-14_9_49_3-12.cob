      *>--- conformance-case
      *> id: SR-14_9_49_3-12
      *> rules: [SR-14.9.49.3-12]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.3 SR12 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.49.3 SR12) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A    PIC 9(3) VALUE 10.
       01 W-ZERO PIC 9(3) VALUE 0.
       01 W-R    PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD-HANDLER SECTION.
           USE AFTER EC EC-SIZE-ZERO-DIVIDE.
       ZD-PARA.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "START"
           DIVIDE W-A BY W-ZERO GIVING W-R
           DISPLAY "AFTER"
           STOP RUN.
