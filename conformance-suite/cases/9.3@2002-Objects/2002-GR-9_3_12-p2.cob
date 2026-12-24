      *>--- conformance-case
      *> id: 2002-GR-9_3_12-p2
      *> rules: [2002-GR-9.3.12-p2, 2014-GR-9.3.12-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:9.3.12 p2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACTC.
       END CLASS ACTC.
       IDENTIFICATION DIVISION.
       CLASS-ID. PCLS USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "GREET FROM EXPANSION".
       END METHOD GREET.
       END FACTORY.
       END CLASS PCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACTC
           CLASS PCLS
           CLASS ECLS EXPANDS PCLS USING ACTC.
       PROCEDURE DIVISION.
           INVOKE ECLS "GREET"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
