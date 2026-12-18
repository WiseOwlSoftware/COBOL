      *>--- conformance-case
      *> id: 2002-GR-8_4_2_5_3-4
      *> rules: [2002-GR-8.4.2.5.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.5.3 GR4 (Object-view). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 OBJ2 USAGE OBJECT REFERENCE C ONLY.
       01 W-X PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING OBJ
           SET OBJ2 TO OBJ AS C ONLY
           INVOKE OBJ2 "GETVAL" RETURNING W-X
           DISPLAY W-X
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM OVTEST.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT METHOD.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS C.
