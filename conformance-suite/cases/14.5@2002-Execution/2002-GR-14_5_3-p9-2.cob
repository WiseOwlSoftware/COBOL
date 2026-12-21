      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p9-2
      *> rules: [2002-GR-14.5.3-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3 p9 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2002:14.5.3 p9: no next executable statement after the last
      *> statement of a source element not under PERFORM, and when a
      *> program or method has no procedure division statements: an
      *> implicit GOBACK is executed (returns to the caller).
       IDENTIFICATION DIVISION.
       CLASS-ID. EMPTYC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. NOTHING.
       PROCEDURE DIVISION.
       END METHOD NOTHING.
       END FACTORY.
       END CLASS EMPTYC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EMPTYC.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "1"
           CALL "FALLP"
           DISPLAY "3"
           CALL "EMPTYP"
           DISPLAY "4"
           INVOKE EMPTYC "NOTHING"
           DISPLAY "5".
       P9.
           DISPLAY "6".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FALLP.
       PROCEDURE DIVISION.
       Q1.
           DISPLAY "2".
       END PROGRAM FALLP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMPTYP.
       PROCEDURE DIVISION.
       END PROGRAM EMPTYP.
       END PROGRAM MAINP.
