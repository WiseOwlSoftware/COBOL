      *>--- conformance-case
      *> id: 2014-GR-9_3_6-p1
      *> rules: [2014-GR-9.3.6-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.6 p1 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ANIMAL" TO R.
       END METHOD SPEAK.
       METHOD-ID. GET PROPERTY SND.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION RETURNING R.
           MOVE "GRUNT" TO R.
       END METHOD.
       END OBJECT.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION RETURNING R.
           MOVE "DOG" TO R.
       END METHOD SPEAK.
       METHOD-ID. GET PROPERTY SND OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION RETURNING R.
           MOVE "WOOF" TO R.
       END METHOD.
       END OBJECT.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG
           PROPERTY SND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PET USAGE OBJECT REFERENCE ANIMAL.
       PROCEDURE DIVISION.
           INVOKE DOG "NEW" RETURNING PET
           DISPLAY "INLINE " PET :: "SPEAK"
           DISPLAY "PROP " SND OF PET
           STOP RUN.
       END PROGRAM MAINPROG.
