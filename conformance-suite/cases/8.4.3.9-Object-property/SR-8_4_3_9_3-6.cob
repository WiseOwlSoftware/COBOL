      *>--- conformance-case
      *> id: SR-8_4_3_9_3-6
      *> rules: [SR-8.4.3.9.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR6 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.3 SR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PropCls INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY Amt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-IN PIC 9(3).
       PROCEDURE DIVISION USING LS-IN.
           MOVE LS-IN TO WS-VAL
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Amt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE WS-VAL TO LS-OUT
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PropCls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PropTest.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PropCls
           PROPERTY Amt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PropCls.
       01 WS-SRC PIC 9(4) VALUE 1234.
       01 WS-OUT PIC 9(3).
       01  WS-OUT-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE PropCls "NEW" RETURNING OBJ
           MOVE WS-SRC TO Amt OF OBJ
           MOVE Amt OF OBJ TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           COMPUTE Amt OF OBJ = 5 + 7
           MOVE Amt OF OBJ TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           STOP RUN.
       END PROGRAM PropTest.
