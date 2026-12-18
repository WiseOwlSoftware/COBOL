      *>--- conformance-case
      *> id: 2002-GR-8_4_2_5_3-2
      *> rules: [2002-GR-8.4.2.5.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.5.3 GR2 (Object-view). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Animal INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak AS "Speak".
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "ANY" TO RES
           GOBACK.
       END METHOD Speak.
       END OBJECT.
       END CLASS Animal.
       IDENTIFICATION DIVISION.
       CLASS-ID. Dog INHERITS FROM Animal.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak AS "Speak" OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "DOG" TO RES
           GOBACK.
       END METHOD Speak.
       END OBJECT.
       END CLASS Dog.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal
           CLASS Dog.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 A USAGE OBJECT REFERENCE Animal.
       01 W PIC X(3).
       PROCEDURE DIVISION.
           INVOKE Animal "New" RETURNING U
           SET A TO U AS Animal
           INVOKE A "Speak" RETURNING W
           DISPLAY W
           INVOKE Dog "New" RETURNING U
           SET A TO U AS Animal
           INVOKE A "Speak" RETURNING W
           DISPLAY W
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM OVTEST.
