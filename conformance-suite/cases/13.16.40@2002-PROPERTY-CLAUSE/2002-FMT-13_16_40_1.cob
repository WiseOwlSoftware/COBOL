      *>--- conformance-case
      *> id: 2002-FMT-13_16_40_1
      *> rules: [2002-FMT-13.16.40.1, FMT-13.18.42.2,
      *>    2014-FMT-13.18.42.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.40.1 (PROPERTY clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item. VAL
      *> OF OBJ and CNT OF OBJ return PIC 9(3) numeric items, so their
      *> device form is the implementor's; by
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
       01 EDT PIC -(5)9.
       PROCEDURE DIVISION.
           INVOKE PROPCLS "New" RETURNING OBJ
           MOVE 7 TO VAL OF OBJ
           MOVE VAL OF OBJ TO EDT
           DISPLAY EDT
           MOVE CNT OF OBJ TO EDT
           DISPLAY EDT
           STOP RUN.
       END PROGRAM PROPTEST.
