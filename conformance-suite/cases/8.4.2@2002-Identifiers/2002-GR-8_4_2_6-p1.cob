      *>--- conformance-case
      *> id: 2002-GR-8_4_2_6-p1
      *> rules: [2002-GR-8.4.2.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.6 p1 (Identifiers). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTEO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXC.
       EXC-PARA.
           IF EXCEPTION-OBJECT = OBJ
               DISPLAY "SAME OBJECT"
           ELSE
               DISPLAY "DIFFERENT OBJECT"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           INVOKE EXC "NEW" RETURNING OBJ
           DISPLAY "RAISING"
           RAISE OBJ
           STOP RUN.
       END PROGRAM TESTEO.
