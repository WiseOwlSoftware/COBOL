      *>--- conformance-case
      *> id: 2002-FMT-13_16_40_1
      *> rules: [2002-FMT-13.16.40.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.40.1 (PROPERTY clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PROPCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9(3) VALUE 1 PROPERTY.
       01 CNT PIC 9(3) VALUE 42 PROPERTY WITH NO SET IS FINAL.
       END OBJECT.
       END CLASS PROPCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PROPCLS
           PROPERTY VAL
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PROPCLS.
       PROCEDURE DIVISION.
           INVOKE PROPCLS "New" RETURNING OBJ
           MOVE 7 TO VAL OF OBJ
           DISPLAY VAL OF OBJ
           DISPLAY CNT OF OBJ
           STOP RUN.
       END PROGRAM PROPTEST.
