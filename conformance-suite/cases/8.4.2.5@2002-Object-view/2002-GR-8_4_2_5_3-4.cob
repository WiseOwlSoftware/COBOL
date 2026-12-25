      *>--- conformance-case
      *> id: 2002-GR-8_4_2_5_3-4
      *> rules: [2002-GR-8.4.2.5.3-4, 2014-GR-8.4.2.5.3-4,
      *>    2014-SR-8.10-T1.50, 2002-SR-8.10-T1.38]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.5.3 GR4 (Object-view). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the program DISPLAYs W-X, an unedited numeric
      *> item (PIC 9(2)); its device form is the implementor's
      *> (14.9.11.4 GR1). Fix: MOVE it to PIC Z9 and DISPLAY that; by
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
       01 W-E PIC Z9.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING OBJ
           SET OBJ2 TO OBJ AS C ONLY
           INVOKE OBJ2 "GETVAL" RETURNING W-X
           MOVE W-X TO W-E
           DISPLAY W-E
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
