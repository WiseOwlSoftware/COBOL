      *>--- conformance-case
      *> id: SR-8_4_3_9_3-5
      *> rules: [SR-8.4.3.9.3-5, 2014-SR-8.4.2.9.2-5,
      *>    2014-GR-8.4.2.9.3-1, 2002-GR-8.4.2.9.3-1,
      *>    2002-SR-8.4.2.9.2-5, GR-8.4.3.9.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR5 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-VAL PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-VAL.
           MOVE 42 TO LS-VAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY VAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 WX PIC X(5).
       01 WN PIC 9(3).
       01  WN-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING OBJ
           MOVE VAL OF OBJ TO WX
           DISPLAY "[" WX "]"
           COMPUTE WN = VAL OF OBJ + 1
           MOVE WN TO WN-E
           DISPLAY WN-E
           STOP RUN.
       END PROGRAM MAINPROG.
