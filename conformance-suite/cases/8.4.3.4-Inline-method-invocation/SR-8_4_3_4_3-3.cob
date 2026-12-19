      *>--- conformance-case
      *> id: SR-8_4_3_4_3-3
      *> rules: [SR-8.4.3.4.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.4.3 SR3 (Inline method invocation). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Calc.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Calc.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Twice.
       DATA DIVISION.
       LINKAGE SECTION.
       01 n PIC 9(4).
       01 r PIC 9(4).
       PROCEDURE DIVISION USING n RETURNING r.
           COMPUTE r = n * 2
           GOBACK.
       END METHOD Twice.
       END FACTORY.
       END CLASS Calc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Calc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 x PIC 9(4) VALUE 21.
       01 y PIC 9(4).
       01  Y-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE Calc :: "Twice" (x) TO y
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
       END PROGRAM MainProg.
