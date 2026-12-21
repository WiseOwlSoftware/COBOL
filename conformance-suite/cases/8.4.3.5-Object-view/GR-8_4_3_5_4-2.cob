      *>--- conformance-case
      *> id: GR-8_4_3_5_4-2
      *> rules: [GR-8.4.3.5.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.5.4 GR2 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL SPEAKS".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U-REF USAGE OBJECT REFERENCE.
       01 A-REF USAGE OBJECT REFERENCE ANIMAL.
       PROCEDURE DIVISION.
           INVOKE ANIMAL "NEW" RETURNING U-REF
           SET A-REF TO U-REF AS ANIMAL
           IF A-REF = U-REF
               DISPLAY "SAME OBJECT"
           ELSE
               DISPLAY "DIFFERENT OBJECT"
           END-IF
           INVOKE U-REF AS ANIMAL "SPEAK"
           INVOKE A-REF "SPEAK"
           STOP RUN.
       END PROGRAM MAINPROG.
