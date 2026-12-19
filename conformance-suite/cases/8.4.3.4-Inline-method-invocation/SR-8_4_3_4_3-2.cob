      *>--- conformance-case
      *> id: SR-8_4_3_4_3-2
      *> rules: [SR-8.4.3.4.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.4.3 SR2 (Inline method invocation). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base
           CLASS Counter.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetValue.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RET-VAL PIC 9(4).
       PROCEDURE DIVISION RETURNING RET-VAL.
           MOVE 42 TO RET-VAL
           GOBACK.
       END METHOD GetValue.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 RES PIC 9(4).
       01  RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING OBJ
           MOVE OBJ :: "GetValue" TO RES
           MOVE RES TO RES-E
           DISPLAY RES-E
           STOP RUN.
       END PROGRAM MAINPROG.
