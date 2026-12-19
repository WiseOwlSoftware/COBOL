      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-5
      *> rules: [2002-SR-8.4.2.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR5 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: a test never DISPLAYs an unedited numeric
      *> item. W1 and W2 are PIC 99; 14.9.11.4 GR1 leaves their device
      *> form to the implementor. MOVE them to PIC Z9 first; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ADDER.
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
       01 E1 PIC Z9.
       01 E2 PIC Z9.
       PROCEDURE DIVISION.
           MOVE ADDER :: "ANSWER" TO W1
           COMPUTE W2 = ADDER :: "ANSWER" + 1
           MOVE W1 TO E1
           MOVE W2 TO E2
           DISPLAY E1
           DISPLAY E2
           STOP RUN.
       END PROGRAM MAINPROG.
