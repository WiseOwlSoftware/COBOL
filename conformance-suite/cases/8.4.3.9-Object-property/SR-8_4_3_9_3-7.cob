      *>--- conformance-case
      *> id: SR-8_4_3_9_3-7
      *> rules: [SR-8.4.3.9.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR7 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Amount.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-AMT PIC 9(4).
       PROCEDURE DIVISION RETURNING LS-AMT.
           MOVE WS-VAL TO LS-AMT
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY Amount.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-NEW PIC 9(4).
       PROCEDURE DIVISION USING LS-NEW.
           COMPUTE WS-VAL = LS-NEW * 2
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
           PROPERTY Amount.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 N PIC 9(4).
       01 R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING OBJ
           MOVE 1234 TO N
           MOVE N TO Amount OF OBJ
           MOVE Amount OF OBJ TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINPROG.
