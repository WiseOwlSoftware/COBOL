      *>--- conformance-case
      *> id: 2002-GR-8_4_2_4_3-1
      *> rules: [2002-GR-8.4.2.4.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.3 GR1 (Inline method invocation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4).
       01 A PIC X(6).
       PROCEDURE DIVISION.
           MOVE CALC :: "TWICE" (X) TO Y
           DISPLAY Y
           COMPUTE Y = CALC :: "TWICE" (X) + 1
           DISPLAY Y
           MOVE CALC :: "TWICE" (X) TO A
           DISPLAY "[" A "]"
           STOP RUN.
       END PROGRAM MAINP.
