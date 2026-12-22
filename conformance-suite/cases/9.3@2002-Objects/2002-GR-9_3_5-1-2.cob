      *>--- conformance-case
      *> id: 2002-GR-9_3_5-1-2
      *> rules: [2002-GR-9.3.5-1, 2014-GR-9.3.6-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.5 GR1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. KLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY GREET"
           EXIT METHOD.
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. VIAREF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 FREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET FREF TO SELF
           INVOKE FREF "GREET"
           EXIT METHOD.
       END METHOD VIAREF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "INSTANCE GREET"
           EXIT METHOD.
       END METHOD GREET.
       END OBJECT.
       END CLASS KLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KLS.
       PROCEDURE DIVISION.
           INVOKE KLS "VIAREF"
           STOP RUN.
       END PROGRAM MAINPROG.
