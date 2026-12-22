      *>--- conformance-case
      *> id: SR-11_7_3-7
      *> rules: [SR-11.7.3-7, 2014-SR-11.7.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR7 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:11.7.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY AMT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NEW-VAL PIC 9(3).
       PROCEDURE DIVISION USING NEW-VAL.
           COMPUTE VAL = NEW-VAL * 2
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY AMT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OUT-VAL PIC 9(3).
       PROCEDURE DIVISION RETURNING OUT-VAL.
           MOVE VAL TO OUT-VAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER
           PROPERTY AMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE COUNTER.
       01 R PIC 9(3).
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE COUNTER "NEW" RETURNING OBJ
           MOVE 21 TO AMT OF OBJ
           MOVE AMT OF OBJ TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINPROG.
