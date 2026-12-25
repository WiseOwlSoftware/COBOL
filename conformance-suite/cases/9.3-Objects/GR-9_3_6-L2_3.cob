      *>--- conformance-case
      *> id: GR-9_3_6-L2_3
      *> rules: [GR-9.3.6-L2.3, GR-9.3.4-p1, 2014-GR-9.3.6-L2.3,
      *>    2014-GR-9.3.4-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:9.3.6 GRL2.3 (Objects). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the API drafts (corrected
      *> against the 2023 text, §2023:9.3.6 GRL2.3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  P-E PIC ZZ9.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE P.
           MOVE P TO P-E
           DISPLAY "PARENT " P-E.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PARENTC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDC INHERITS FROM PARENTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  P-E PIC ZZ9.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE P.
           MOVE P TO P-E
           DISPLAY "CHILD " P-E.
       END METHOD SHOW.
       END OBJECT.
       END CLASS CHILDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTC
           CLASS CHILDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PARENTC.
       01 W PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
           INVOKE CHILDC "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING BY VALUE W
           INVOKE PARENTC "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING BY VALUE W
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
