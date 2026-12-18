      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-5
      *> rules: [2002-SR-8.4.2.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR5 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ADDER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ADDER.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ANSWER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           GOBACK.
       END METHOD ANSWER.
       END FACTORY.
       END CLASS ADDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ADDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC 99.
       01 W2 PIC 99.
       PROCEDURE DIVISION.
           MOVE ADDER :: "ANSWER" TO W1
           COMPUTE W2 = ADDER :: "ANSWER" + 1
           DISPLAY W1
           DISPLAY W2
           STOP RUN.
       END PROGRAM MAINPROG.
