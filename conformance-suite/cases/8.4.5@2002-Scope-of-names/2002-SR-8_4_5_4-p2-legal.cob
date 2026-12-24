      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p2-legal
      *> rules: [2002-SR-8.4.5.4-p2, 2014-SR-8.4.5.4-p2, SR-8.4.6.5-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.4 p2 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.4.6.5 p2 is the same rule. Fails if one of the methods
      *> is refused, or another one is invoked.
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL GREET".
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. RELAY.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL RELAY".
           INVOKE SELF "GREET".
       END METHOD RELAY.
       END OBJECT.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "DOG GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-OBJ USAGE OBJECT REFERENCE.
       01 D-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE ANIMAL "NEW" RETURNING A-OBJ.
           INVOKE DOG "NEW" RETURNING D-OBJ.
           INVOKE A-OBJ "GREET".
           INVOKE D-OBJ "GREET".
           INVOKE D-OBJ "RELAY".
           STOP RUN.
       END PROGRAM MAINPROG.
