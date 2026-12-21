      *>--- conformance-case
      *> id: GR-9_3_5_3-1
      *> rules: [GR-9.3.5.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.5.3 GR1 (Polymorphism). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:9.3.5.3 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Animal INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL SPEAK".
       END METHOD Speak.
       IDENTIFICATION DIVISION.
       METHOD-ID. Sleep.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL SLEEP".
       END METHOD Sleep.
       END OBJECT.
       END CLASS Animal.
       IDENTIFICATION DIVISION.
       CLASS-ID. Dog INHERITS FROM Animal.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "DOG SPEAK".
       END METHOD Speak.
       END OBJECT.
       END CLASS Dog.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PolyTest.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal
           CLASS Dog.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-REF USAGE OBJECT REFERENCE Animal.
       PROCEDURE DIVISION.
           INVOKE Dog "New" RETURNING A-REF
           INVOKE A-REF "Speak"
           INVOKE A-REF "Sleep"
           INVOKE Animal "New" RETURNING A-REF
           INVOKE A-REF "Sleep"
           INVOKE A-REF "Speak"
           STOP RUN.
       END PROGRAM PolyTest.
