      *>--- conformance-case
      *> id: 2002-GR-9_3_13-p1
      *> rules: [2002-GR-9.3.13-p1, 2014-GR-9.3.13-p1,
      *>    2014-GR-9.3.13-p2, 2002-GR-9.3.13-p2]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:9.3.13 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I-GEN USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       END METHOD SHOW.
       END INTERFACE I-GEN.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I-GEN
           INTERFACE I-INT EXPANDS I-GEN USING BASE.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I-INT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS C1
           INTERFACE I-GEN
           INTERFACE I-INT EXPANDS I-GEN USING BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE I-INT.
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING R.
           INVOKE R "SHOW".
           STOP RUN.
       END PROGRAM MAIN.
