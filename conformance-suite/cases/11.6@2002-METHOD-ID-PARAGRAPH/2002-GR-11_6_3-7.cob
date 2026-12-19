      *>--- conformance-case
      *> id: 2002-GR-11_6_3-7
      *> rules: [2002-GR-11.6.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.3 GR7 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SET
      *> phrase: 'this method is a set property method for
      *> property-name-1'; MOVE 21 TO Amount OF OBJ runs the set method
      *> (doubling), so the get returns 042. But WS-N is unedited
      *> numeric; by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       METHOD-ID. SET PROPERTY Amount.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-IN PIC 9(3).
       PROCEDURE DIVISION USING LS-IN.
           COMPUTE WS-VAL = LS-IN * 2
           EXIT METHOD.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Amount.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE WS-VAL TO LS-OUT
           EXIT METHOD.
       END METHOD.
       END OBJECT.
       END CLASS PropCls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PropCls
           PROPERTY Amount.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PropCls.
       01 WS-N PIC 9(3).
       01 WS-A PIC X(3).
       PROCEDURE DIVISION.
           INVOKE PropCls "New" RETURNING OBJ
           MOVE 21 TO Amount OF OBJ
           MOVE Amount OF OBJ TO WS-N
           MOVE WS-N TO WS-A
           DISPLAY WS-A
           STOP RUN.
       END PROGRAM MAINPROG.
