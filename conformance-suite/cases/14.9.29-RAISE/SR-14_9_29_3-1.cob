      *>--- conformance-case
      *> id: SR-14_9_29_3-1
      *> rules: [SR-14.9.29.3-1, SR-14.9.29.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.29.3 SR1 (RAISE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.29.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
           DISPLAY "HANDLED "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
           DISPLAY "BEFORE".
           RAISE EXCEPTION EC-SIZE-OVERFLOW.
           DISPLAY "AFTER".
           STOP RUN.
